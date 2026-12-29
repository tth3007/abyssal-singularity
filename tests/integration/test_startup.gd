extends RefCounted

const MAIN_UI_TEST = preload("res://tests/integration/test_main_ui.gd")
const VIEWPORTS: Array[Vector2i] = [Vector2i(360, 800), Vector2i(412, 915), Vector2i(320, 568)]


func run(tree: SceneTree) -> PackedStringArray:
	var failures := PackedStringArray()
	if ProjectSettings.get_setting("display/window/handheld/orientation") != DisplayServer.SCREEN_PORTRAIT:
		failures.append("Expected Android portrait orientation.")
	var manager: GameManagerNode = tree.root.get_node_or_null("GameManager") as GameManagerNode
	if manager == null or manager.is_started():
		return ["Expected an unstarted GameManager Autoload."]
	TranslationServer.set_locale("vi_VN")
	var scene_path: String = ProjectSettings.get_setting("application/run/main_scene")
	if tree.change_scene_to_file(scene_path) != OK:
		return ["Could not open the configured main scene."]
	await tree.scene_changed
	if TranslationServer.get_locale() != "vi":
		failures.append("Fresh startup must resolve vi_VN to the supported Vietnamese locale.")
	if not manager.is_started():
		return ["The main scene did not start GameManager."]
	var deadline := tree.create_timer(2.0)
	var starting_essence := {"m": "0", "e": "0"}
	while deadline.time_left > 0.0 and manager.snapshot().economy.essence == starting_essence:
		await tree.process_frame
	var earned_essence := _essence(manager)
	if earned_essence == null or earned_essence.compare(BigNumber.new()) <= 0:
		failures.append("The configured main scene did not produce Essence during processing.")
	# Exercise an actual Autoload command through the same boot path as players.
	if manager.buy_rune("flame").error_code != PurchaseResult.Code.INSUFFICIENT_ESSENCE:
		failures.append("The scene-started GameManager must reject an unaffordable unlock.")
	var capture_dir: String = _capture_directory()
	var locale := TranslationServer.get_locale()
	var shell := tree.current_scene.get_node("MainShell") as MainShell
	for language: String in ["en", "vi"]:
		shell._set_language(language)
		for viewport: Vector2i in VIEWPORTS:
			await _check_layout(tree, viewport, capture_dir, failures)
	# The headless runner starts with a 64 × 64 window unless a resolution is supplied.
	tree.root.size = VIEWPORTS[0]
	tree.root.content_scale_size = VIEWPORTS[0]
	shell._set_language(locale)
	await tree.process_frame
	failures.append_array(await MAIN_UI_TEST.new().run(tree, manager))
	if manager.snapshot().runes.blood.level != 1 or manager.snapshot().rebirth_count != 1:
		failures.append("The UI loop did not return Blood to its initial level after Rebirth.")
	var before_reload := _essence(manager)
	# Simulate a system language different from the last choice before rebuilding the scene.
	TranslationServer.set_locale("en_GB")
	if tree.reload_current_scene() != OK:
		failures.append("Could not reload the main scene.")
	else:
		await tree.scene_changed
		var restored_shell := tree.current_scene.get_node("MainShell") as MainShell
		restored_shell._open("settings")
		var option := restored_shell._settings._options
		if TranslationServer.get_locale() != "vi" or option.get_item_metadata(option.selected) != "vi":
			failures.append("Restart must restore saved Vietnamese in both game text and Settings.")
		if tree.root.get_node_or_null("GameManager") != manager or not manager.is_started():
			failures.append("Reloading the main scene lost the started GameManager.")
		else:
			var reloaded_essence := _essence(manager)
			if reloaded_essence == null or (
				before_reload != null and reloaded_essence.compare(before_reload) < 0
			):
				failures.append("Reloading the main scene reset earned Essence.")
	if manager.save_game() != SaveResult.Code.SAVED:
		failures.append("Main scene could not save the purchased level.")
	var fresh := GameManagerNode.new()
	GameBootstrap.start(fresh)
	if fresh.snapshot() != manager.snapshot():
		failures.append("Fresh bootstrap lost progress saved by the scene Autoload.")
	fresh.free()
	return failures


func _essence(manager: GameManagerNode) -> BigNumber:
	return BigNumber.deserialize(manager.snapshot().economy.essence)


func _check_layout(
		tree: SceneTree, viewport: Vector2i, capture_dir: String, failures: PackedStringArray
) -> void:
	tree.root.size = viewport
	tree.root.content_scale_size = viewport
	for frame: int in 4:
		await tree.process_frame
	var shell: Control = tree.current_scene.get_node("MainShell") as Control
	var content: Control = shell.get_node("%SafeContent") as Control
	var bounds: Rect2 = content.get_global_rect().grow(0.5)
	if not shell.get_global_rect().grow(0.5).encloses(content.get_global_rect()):
		failures.append("%s (%s): safe content %s exceeds shell %s." % [viewport, TranslationServer.get_locale(), content.get_global_rect(), shell.get_global_rect()])
	var title := shell.find_child("Title", true, false) as Control
	var resource := shell.find_child("ResourceHeader", true, false) as Control
	var runes: Control = (shell as MainShell)._runes
	var tabs: Array[Button] = shell._navigation.tabs.filter(func(tab: Button) -> bool: return tab.visible)
	for control: Control in [title, resource, runes] + tabs:
		if control == null or not bounds.encloses(control.get_global_rect()):
			failures.append("%s: a shell section is clipped or missing." % viewport)
	if title != null and resource != null and runes != null:
		var resource_rect := resource.get_global_rect()
		if title.get_global_rect().intersects(resource_rect) or resource_rect.intersects(runes.get_global_rect()):
			failures.append("%s: shell sections overlap." % viewport)
	if tabs.size() != 4 or not tabs.all(func(tab: Button) -> bool:
		return tab.text.is_empty() and tab.icon != null and not tab.accessibility_name.is_empty()
	):
		failures.append("Four accessible icon-only tabs must be visible at launch.")
	# The interactive stat strip reserves a full 48 px touch row.
	var header_height := resource.get_global_rect().end.y - bounds.position.y
	if viewport.x == 360 and (header_height < 100.0 or header_height > 138.0):
		failures.append("Expected a compact header at 360px, got %.1f logical pixels." % header_height)
	if tree.root.size != viewport:
		failures.append("Requested %s, got %s." % [viewport, tree.root.size])
	if not capture_dir.is_empty():
		await RenderingServer.frame_post_draw
		var file_path: String = capture_dir.path_join("runes-%dx%d-%s.png" % [viewport.x, viewport.y, TranslationServer.get_locale()])
		if tree.root.get_texture().get_image().save_png(file_path) != OK:
			failures.append("Could not save %s." % file_path)
	print("Checked portrait layout at %dx%d (%s)." % [viewport.x, viewport.y, TranslationServer.get_locale()])


func _capture_directory() -> String:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--capture-dir="):
			return argument.trim_prefix("--capture-dir=")
	return ""
