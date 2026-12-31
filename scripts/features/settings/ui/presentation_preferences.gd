class_name PresentationPreferences
extends RefCounted

const FILE_NAME := "presentation" + ".cfg"
const SECTION := "interface"
const KEY := "locale"

var _path: String


func _init(directory: String) -> void:
	if directory.is_empty():
		return
	var root := DirAccess.open(directory)
	if root != null and not root.is_link(FILE_NAME):
		_path = directory.path_join(FILE_NAME)


func locale() -> String:
	var settings := ConfigFile.new()
	var effective := TranslationServer.get_locale()
	if _path.is_empty() or settings.load(_path) != OK:
		return supported_locale(effective)
	var stored: Variant = settings.get_value(SECTION, KEY, effective)
	return supported_locale(stored if stored is String else effective)


func save_locale(locale_code: String) -> Error:
	var settings := ConfigFile.new()
	if _path.is_empty():
		return ERR_UNAVAILABLE
	var result := settings.load(_path)
	if result != OK and result != ERR_FILE_NOT_FOUND:
		return result
	settings.set_value(SECTION, KEY, supported_locale(locale_code))
	return settings.save(_path)


static func supported_locale(locale_code: String) -> String:
	var language := locale_code.to_lower().replace("-", "_").get_slice("_", 0)
	return "vi" if language == "vi" else "en"
