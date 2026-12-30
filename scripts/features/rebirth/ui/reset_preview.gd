class_name ResetPreview
extends RefCounted

const ASCEND_ICON := preload("res://assets/ui/icons/rune_detail_ascension.png")
const REBIRTH_ICON := preload("res://assets/ui/concept/core.png")


static func ascension(game: GameManagerNode, entry: Dictionary) -> Dictionary:
	var view := game.ascension_comparison(entry.id)
	var current: Dictionary = view.before
	var next: Dictionary = view.after
	var rows: Array[Array] = [
		ComparisonTable.row("stat.level", current.get("level"), next.get("level")),
		ComparisonTable.row("stat.max_level", current.get("cap"), next.get("cap")),
		ComparisonTable.row("layer.ascension", current.get("ascension"), next.get("ascension")),
		ComparisonTable.row("stat.power", _amount(current, "power"), _amount(next, "power")),
		ComparisonTable.row("comparison.speed_per_second", current.get("speed"), next.get("speed")),
		ComparisonTable.row("stat.gain_per_cycle", _amount(current, "gain"), _amount(next, "gain")),
	]
	var body: String = TranslationServer.translate("comparison.ascension_keep") if view.ok else error_text(ProgressionResult.new(view.error_code))
	return {
		"title": TranslationServer.translate("comparison.ascension_title") % UiParts.rune_name(entry),
		"body": body, "rows": rows,
		"layout_note": TranslationServer.translate("comparison.ascension_keep"),
		"icon": ASCEND_ICON, "divider_after": 3, "ready": view.ok, "action": "layer.ascension",
	}


static func rebirth_snapshot(game: GameManagerNode) -> Dictionary:
	var quote := game.preview_rebirth()
	var view := {"ok": quote.ok, "error_code": quote.error_code}
	if quote.ok:
		view["reward"] = quote.reward.serialize()
		view["balance_after"] = quote.balance_after.serialize()
	return view


static func rebirth(game: GameManagerNode, quote: RebirthQuote) -> Dictionary:
	var view := game.rebirth_comparison(quote)
	var rows := _rebirth_rows(view.before, view.after, quote.cycle >= 0)
	return {
		"title": TranslationServer.translate("layer.rebirth"),
		"body": "", "rows": rows, "summary": [
			TranslationServer.translate("comparison.rebirth_reset"),
			TranslationServer.translate("awakening.rebirth_keep" if quote.cycle >= 0 else "comparison.rebirth_keep"),
		],
		"icon": REBIRTH_ICON, "divider_after": 3, "ready": view.ok, "action": "layer.rebirth",
	}


static func _rebirth_rows(current: Dictionary, next: Dictionary, cycle: bool) -> Array[Array]:
	var after_wallet: Dictionary = next.get("economy", {})
	var after_runes: Dictionary = next.get("runes", {})
	var total := "/%d" % current.runes.size()
	return [
		ComparisonTable.row("currency.essence", _amount(current.economy, "essence"), _amount(after_wallet, "essence")),
		ComparisonTable.row("comparison.unlocked_runes", _unlocked(current.runes),
			_unlocked(after_runes) if not after_runes.is_empty() else null, total),
		ComparisonTable.row("comparison.blood_level", current.runes.blood.level, after_runes.get("blood", {}).get("level")),
		ComparisonTable.row("currency.soul_shards", _amount(current.economy, "soul_shards"), _amount(after_wallet, "soul_shards")),
		ComparisonTable.row("awakening.cycle_count" if cycle else "comparison.rebirth_count",
			current.awakening.ts if cycle else current.rebirth_count,
			next.get("awakening", {}).get("ts") if cycle else next.get("rebirth_count")),
	]


static func _unlocked(runes: Dictionary) -> int:
	return runes.values().filter(func(rune: Dictionary) -> bool: return rune.unlocked).size()


static func _amount(snapshot: Dictionary, key: String) -> BigNumber:
	return BigNumber.deserialize(snapshot[key]) if snapshot.has(key) else null


static func error_text(result: ProgressionResult) -> String:
	return TranslationServer.translate(error_key(result))


static func error_key(result: ProgressionResult) -> String:
	match result.error_code:
		ProgressionResult.Code.BELOW_CAP:
			return "reset.below_cap"
		ProgressionResult.Code.SAVE_FAILED:
			return "status.save_failed"
		ProgressionResult.Code.INSUFFICIENT_SHARDS:
			return "status.insufficient_soul_shards"
		ProgressionResult.Code.LEVEL_CAP:
			return "status.maxed"
		ProgressionResult.Code.STALE_QUOTE:
			return "awakening.stale_quote"
		ProgressionResult.Code.NUMERIC_LIMIT:
			return "awakening.numeric_limit"
		ProgressionResult.Code.ALREADY_OWNED:
			return "awakening.owned"
		ProgressionResult.Code.LOCKED:
			return "status.sealed"
		_:
			return "status.unavailable"
