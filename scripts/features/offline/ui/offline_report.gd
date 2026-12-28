class_name OfflineReport
extends RefCounted


static func details(seconds: int, gain: Dictionary) -> String:
	@warning_ignore("integer_division")
	var hours := seconds / 3600
	@warning_ignore("integer_division")
	var minutes := seconds % 3600 / 60
	var duration := TranslationServer.translate("offline.time_format") % [hours, minutes, seconds % 60]
	return "%s\n\n%s\n%s" % [
		TranslationServer.translate("offline.duration_format") % duration,
		TranslationServer.translate("offline.gain_format") % UiParts.number(gain),
		TranslationServer.translate("offline.claimed"),
	]
