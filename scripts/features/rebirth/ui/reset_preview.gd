class_name ResetPreview
extends RefCounted

const ASCEND_ICON := preload("res://assets/ui/icons/ascension.png")
const REBIRTH_ICON := preload("res://assets/ui/icons/rebirth.png")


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
		"title": TranslationServer.translate("comparison.confirm_ascension"),
		"intro": UiParts.rune_name(entry), "body": body, "rows": rows,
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


static func rebirth(game: GameManagerNode, threshold: Dictionary) -> Dictionary:
	var view := game.rebirth_comparison()
	var rows := _rebirth_rows(view.before, view.after)
	var body: String
	var chip := ComparisonTable.EMPTY_VALUE
	if view.ok:
		chip = "+" + UiParts.localized_number(view.reward)
		body = TranslationServer.translate("comparison.rebirth_keep")
	elif view.error_code == ProgressionResult.Code.BELOW_THRESHOLD:
		body = TranslationServer.translate("reset.threshold_format") % UiParts.localized_number(threshold)
	else:
		body = error_text(ProgressionResult.new(view.error_code))
	return {
		"title": TranslationServer.translate("reset.rebirth_preview"), "intro": "",
		"body": body, "rows": rows, "layout_note": TranslationServer.translate("comparison.rebirth_keep"),
		"icon": REBIRTH_ICON, "chip": chip, "divider_after": 3, "ready": view.ok, "action": "layer.rebirth",
	}


static func _rebirth_rows(current: Dictionary, next: Dictionary) -> Array[Array]:
	var after_wallet: Dictionary = next.get("economy", {})
	var after_runes: Dictionary = next.get("runes", {})
	var total := "/%d" % current.runes.size()
	return [
		ComparisonTable.row("currency.essence", _amount(current.economy, "essence"), _amount(after_wallet, "essence")),
		ComparisonTable.row("comparison.unlocked_runes", _unlocked(current.runes),
			_unlocked(after_runes) if not after_runes.is_empty() else null, total),
		ComparisonTable.row("comparison.blood_level", current.runes.blood.level, after_runes.get("blood", {}).get("level")),
		ComparisonTable.row("currency.soul_shards", _amount(current.economy, "soul_shards"), _amount(after_wallet, "soul_shards")),
		ComparisonTable.row("comparison.rebirth_count", current.rebirth_count, next.get("rebirth_count")),
	]


static func _unlocked(runes: Dictionary) -> int:
	return runes.values().filter(func(rune: Dictionary) -> bool: return rune.unlocked).size()


static func _amount(snapshot: Dictionary, key: String) -> BigNumber:
	return BigNumber.deserialize(snapshot[key]) if snapshot.has(key) else null


static func error_text(result: ProgressionResult) -> String:
	match result.error_code:
		ProgressionResult.Code.BELOW_CAP:
			return TranslationServer.translate("reset.below_cap")
		ProgressionResult.Code.SAVE_FAILED:
			return TranslationServer.translate("status.save_failed")
		ProgressionResult.Code.INSUFFICIENT_SHARDS:
			return TranslationServer.translate("status.insufficient_soul_shards")
		ProgressionResult.Code.LEVEL_CAP:
			return TranslationServer.translate("status.maxed")
		_:
			return TranslationServer.translate("status.unavailable")
