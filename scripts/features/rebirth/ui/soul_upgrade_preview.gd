class_name SoulUpgradePreview
extends RefCounted


static func details(upgrade: Dictionary, wallet: Dictionary, active: bool) -> Dictionary:
	var id: String = upgrade.id
	var key := "upgrade.%s" % id
	var has_offer: bool = not upgrade.cost.is_empty()
	var ready: bool = active and upgrade.allowed
	var rows: Array[Array] = [
		ComparisonTable.row("stat.level", upgrade.level, upgrade.next_level if has_offer else null),
		ComparisonTable.row(key, upgrade.before, upgrade.after if has_offer else null,
			"", "+" if upgrade.effect == "exponent" else "×"),
		ComparisonTable.row("currency.soul_shards", BigNumber.deserialize(wallet),
			BigNumber.deserialize(upgrade.balance_after) if ready else null),
	]
	var chip := UiParts.localized_number(upgrade.cost) if has_offer else ComparisonTable.EMPTY_VALUE
	var body := String(TranslationServer.translate("shop.subtitle"))
	if not ready:
		var code: ProgressionResult.Code = upgrade.error_code if active else ProgressionResult.Code.UNAVAILABLE
		var status := ResetPreview.error_text(ProgressionResult.new(code))
		body += "\n" + status
	return {
		"title": TranslationServer.translate("comparison.shop_title") % TranslationServer.translate(key),
		"intro": "", "body": body, "rows": rows, "chip": chip,
		"layout_note": "%s\n%s" % [TranslationServer.translate("shop.subtitle"),
			TranslationServer.translate("status.insufficient_soul_shards")],
		"icon": SoulUpgradeCard.ART.get(id, SoulUpgradeCard.STONES), "ready": false, "action": "",
	}
