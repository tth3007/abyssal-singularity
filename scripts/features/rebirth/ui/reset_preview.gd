class_name ResetPreview
extends RefCounted

const ASCEND_ICON := preload("res://assets/ui/icons/ascension.png")
const REBIRTH_ICON := preload("res://assets/ui/icons/rebirth.png")


static func ascension(game: GameManagerNode, entry: Dictionary) -> Dictionary:
	var quote = game.preview_ascension(entry.id)
	var body := TranslationServer.translate("reset.ascend_info")
	if quote.ok:
		body += "\n\n" + (TranslationServer.translate("reset.ascend_format") % [
			quote.next_ascension, quote.next_level_cap, String.num(quote.speed_before, 3),
			String.num(quote.speed_after, 3), UiParts.amount(quote.gain_before), UiParts.amount(quote.gain_after),
		])
	else:
		body += "\n\n" + error_text(quote)
	return {"title": "%s · %s" % [TranslationServer.translate("layer.ascension"), UiParts.rune_name(entry)], "body": body, "icon": ASCEND_ICON, "ready": quote.ok}


static func rebirth_snapshot(game: GameManagerNode) -> Dictionary:
	var quote = game.preview_rebirth()
	var view := {"ok": quote.ok, "error_code": quote.error_code}
	if quote.ok:
		view["reward"] = quote.reward.serialize()
		view["balance_after"] = quote.balance_after.serialize()
	return view


static func rebirth(quote: Dictionary, threshold: Dictionary) -> Dictionary:
	var body := TranslationServer.translate("reset.rebirth_info")
	if quote.ok:
		body += "\n\n" + (TranslationServer.translate("reset.rebirth_reward") % [
			UiParts.localized_number(quote.reward), UiParts.localized_number(quote.balance_after),
		])
	elif quote.error_code == ProgressionResult.Code.BELOW_THRESHOLD:
		body += "\n\n" + (TranslationServer.translate("reset.threshold_format") % UiParts.number(threshold))
	else:
		body += "\n\n" + error_text(ProgressionResult.new(quote.error_code))
	return {"title": TranslationServer.translate("reset.rebirth_preview"), "body": body, "icon": REBIRTH_ICON, "ready": quote.ok}


static func error_text(result: ProgressionResult) -> String:
	match result.error_code:
		ProgressionResult.Code.BELOW_CAP:
			return TranslationServer.translate("reset.below_cap")
		ProgressionResult.Code.SAVE_FAILED:
			return TranslationServer.translate("status.save_failed")
		_:
			return TranslationServer.translate("status.unavailable")
