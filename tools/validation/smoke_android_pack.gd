extends SceneTree


func _initialize() -> void:
	_check_export.call_deferred()


func _check_export() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty() and not _check_launcher(args[0]):
		return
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
	if not OS.has_feature("abyssal_qa") or current_scene.find_child("GmEntry", true, false) == null:
		_fail("QA package must load the GM entry via its custom feature.")
		return
	print("APK assets: JSON catalog, 10 typed Rune visuals/icons, theme, localization and main scene passed.")
	quit()



func _check_launcher(directory: String) -> bool:
	var sources := {
		"icon.webp": "res://assets/ui/launcher/abyssal_singularity.png",
		"icon_foreground.webp": "res://assets/ui/launcher/adaptive_foreground.png",
		"icon_background.webp": "res://assets/ui/launcher/adaptive_background.png",
	}
	if ProjectSettings.get_setting("application/config/icon") != sources["icon.webp"]:
		_fail("The packaged project icon does not point to the approved asset.")
		return false
	var sizes := {"mipmap": 192, "mipmap-mdpi-v4": 48, "mipmap-hdpi-v4": 72,
		"mipmap-xhdpi-v4": 96, "mipmap-xxhdpi-v4": 144, "mipmap-xxxhdpi-v4": 192}
	for name: String in sources:
		var texture := ResourceLoader.load(sources[name]) as Texture2D
		if texture == null:
			_fail("Missing approved launcher source: " + sources[name])
			return false
		var source := texture.get_image()
		if source.is_compressed():
			source.decompress()
		for density: String in sizes:
			var actual := Image.load_from_file(directory.path_join(density).path_join(name))
			var target: int = sizes[density]
			if name != "icon.webp":
				target = target * 9 / 4
			if actual == null or actual.get_size() != Vector2i(target, target):
				_fail("Invalid launcher resource size: %s/%s" % [density, name])
				return false
			if _launcher_error(source, actual, target) > 0.10:
				_fail("Launcher resource differs from approved artwork: %s/%s" % [density, name])
				return false
	print("APK launcher: all 18 density resources match the approved Dị Điểm artwork.")
	return true


func _launcher_error(source: Image, actual: Image, target: int) -> float:
	# Compare decoded visual content, not WebP bytes (encoder and resize may differ).
	# Premultiply RGB by alpha so invisible transparent RGB does not affect the result.
	var expected := source.duplicate() as Image
	expected.resize(target, target, Image.INTERPOLATE_LANCZOS)
	expected.resize(32, 32, Image.INTERPOLATE_LANCZOS)
	actual.resize(32, 32, Image.INTERPOLATE_LANCZOS)
	var total := 0.0
	for y: int in 32:
		for x: int in 32:
			var a := expected.get_pixel(x, y)
			var b := actual.get_pixel(x, y)
			total += absf(a.r * a.a - b.r * b.a) + absf(a.g * a.a - b.g * b.a)
			total += absf(a.b * a.a - b.b * b.a) + absf(a.a - b.a)
	return total / (32.0 * 32.0 * 4.0)


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
