class_name ResetPreview
extends RefCounted

const ASCEND_ICON := preload("res://assets/ui/icons/rune_detail_ascension.png")
const REBIRTH_ICON := preload("res://assets/ui/concept/core_rebirth_ready.png")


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
		ComparisonTable.row("stat.level_cost", _amount(current, "cost"), _amount(next, "cost"), "", "", true),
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
		ProgressionResult.Code.INSUFFICIENT_MATTER:
			return "status.insufficient_matter"
		ProgressionResult.Code.INSUFFICIENT_ENERGY:
			return "status.insufficient_energy"
		ProgressionResult.Code.INSUFFICIENT_POINTS:
			return "talent.no_points"
		ProgressionResult.Code.BELOW_THRESHOLD:
			return "status.below_threshold"
		ProgressionResult.Code.RESONANCE_CAPACITY:
			return "resonance.no_slot"
		ProgressionResult.Code.LEVEL_CAP, ProgressionResult.Code.ASCENSION_CAP:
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


static func purchase_error_key(result: Variant) -> String:
	match result.error_code:
		result.Code.INSUFFICIENT_ESSENCE:
			return "status.insufficient_essence"
		result.Code.LOCKED:
			return "status.locked"
		result.Code.LEVEL_CAP:
			return "status.maxed"
		result.Code.ALREADY_UNLOCKED:
			return "status.unlocked"
		result.Code.NUMERIC_LIMIT:
			return "awakening.numeric_limit"
		_:
			return "status.unavailable"
