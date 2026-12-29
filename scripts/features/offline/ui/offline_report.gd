class_name OfflineReport
extends RefCounted


static func duration(seconds: int) -> String:
	@warning_ignore("integer_division")
	var hours := seconds / 3600
	@warning_ignore("integer_division")
	var minutes := seconds % 3600 / 60
	var time := TranslationServer.translate("offline.time_format") % [hours, minutes, seconds % 60]
	return TranslationServer.translate("offline.duration_format") % time
