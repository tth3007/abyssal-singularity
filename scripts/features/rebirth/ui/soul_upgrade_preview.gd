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
	var body := ""
	if has_offer:
		body = TranslationServer.translate("comparison.soul_cost") % UiParts.localized_number(upgrade.cost)
	if not ready:
		var code: ProgressionResult.Code = upgrade.error_code if active else ProgressionResult.Code.UNAVAILABLE
		var status := ResetPreview.error_text(ProgressionResult.new(code))
		body = body + "\n" + status if has_offer else status
	return {
		"title": TranslationServer.translate("comparison.shop_title") % TranslationServer.translate(key),
		"intro": TranslationServer.translate("shop.subtitle"), "body": body, "rows": rows,
		"icon": SoulUpgradeCard.ART.get(id, SoulUpgradeCard.STONES), "ready": ready, "action": "action.upgrade",
	}
