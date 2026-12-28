extends SceneTree


func _initialize() -> void:
	_check_export.call_deferred()


func _check_export() -> void:
	var service := ConfigService.new()
	var catalog := service.load_catalog()
	if catalog == null or catalog.rune_ids().size() != 10:
		_fail("Expected ten Rune definitions from the exported JSON: %s" % service.errors())
		return
	var visuals := RuneVisualRepository.new()
	for id: String in catalog.rune_ids():
		var visual := visuals.lookup(id, catalog.rune(id).visual_id)
		if visual == null or visual.icon == null or visual.icon.get_width() <= 0:
			_fail("Failed to resolve the exported Rune visual for %s." % id)
			return
	if not ResourceLoader.load("res://resources/themes/dark_fantasy.tres") is Theme:
		_fail("Failed to load the exported theme.")
		return
	var locale := TranslationServer.get_locale()
	TranslationServer.set_locale("vi")
	var localized := TranslationServer.translate("game.title")
	TranslationServer.set_locale(locale)
	if localized != "Vực Thẳm Vô Tận":
		_fail("Failed to load the exported Vietnamese translations.")
		return
	if change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene")) != OK:
		_fail("Failed to open the exported main scene.")
		return
	await scene_changed
	var manager := root.get_node_or_null("GameManager") as GameManagerNode
	if manager == null or not manager.is_started():
		_fail("Exported main scene did not start the game.")
		return
	print("APK assets: JSON catalog, 10 typed Rune visuals/icons, theme, localization and main scene passed.")
	quit()


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
