class_name OfflineReport
extends RefCounted


static func duration(seconds: int) -> String:
	@warning_ignore("integer_division")
	var hours := seconds / 3600
	@warning_ignore("integer_division")
	var minutes := seconds % 3600 / 60
	return TranslationServer.translate("offline.time_format") % [hours, minutes, seconds % 60]


static func rewards(essence: Dictionary, energy: BigNumber, matter: int) -> Array[Dictionary]:
	var rows: Array[Dictionary] = [{
		"key": "currency.essence", "icon": preload("res://assets/ui/concept/essence.png"),
		"amount": UiParts.compact_number(essence),
	}]
	if energy.compare(BigNumber.new()) > 0:
		rows.append({"key": "purification.energy", "icon": preload("res://assets/ui/icons/mvp2/purification/energy.png"),
			"amount": UiParts.compact_number(energy.serialize())})
	if matter > 0:
		rows.append({"key": "currency.dark_matter", "icon": preload("res://assets/ui/icons/mvp2/dark_matter.png"),
			"amount": UiParts.wallet_number(BigNumber.parse(str(matter)).serialize())})
	return rows
