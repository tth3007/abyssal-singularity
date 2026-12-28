extends RefCounted

const VIEWPORTS: Array[Vector2i] = [Vector2i(360, 800), Vector2i(412, 915), Vector2i(320, 568)]


func run(tree: SceneTree) -> PackedStringArray:
	var failures := PackedStringArray()
	if ProjectSettings.get_setting("display/window/handheld/orientation") != DisplayServer.SCREEN_PORTRAIT:
		failures.append("Expected Android portrait orientation.")
	var manager: GameManagerNode = tree.root.get_node_or_null("GameManager") as GameManagerNode
	if manager == null or manager.is_started():
		return ["Expected an unstarted GameManager Autoload."]
	var scene_path: String = ProjectSettings.get_setting("application/run/main_scene")
	if tree.change_scene_to_file(scene_path) != OK:
		return ["Could not open the configured main scene."]
	await tree.scene_changed
	if not manager.is_started():
		failures.append("The main scene did not start GameManager.")
	var capture_dir: String = _capture_directory()
	for viewport: Vector2i in VIEWPORTS:
		await _check_layout(tree, viewport, capture_dir, failures)
	if tree.reload_current_scene() != OK:
		failures.append("Could not reload the main scene.")
	else:
		await tree.scene_changed
		if tree.root.get_node_or_null("GameManager") != manager or not manager.is_started():
			failures.append("Reloading the main scene lost the started GameManager.")
	return failures


func _check_layout(
		tree: SceneTree, viewport: Vector2i, capture_dir: String, failures: PackedStringArray
) -> void:
	tree.root.size = viewport
	await tree.process_frame
	await tree.process_frame
	var shell: Control = tree.current_scene.get_node("MainShell") as Control
	var content: Control = shell.get_node("%SafeContent") as Control
	var bounds: Rect2 = content.get_global_rect().grow(0.5)
	if not shell.get_global_rect().encloses(content.get_global_rect()):
		failures.append("%s: safe content exceeds the shell." % viewport)
	for node_path: String in ["%Title", "%ResourcePreview", "%RunePreview", "%VoidCore"]:
		var control: Control = shell.get_node(node_path) as Control
		if not bounds.encloses(control.get_global_rect()):
			failures.append("%s: %s is clipped." % [viewport, node_path])
	var title: Control = shell.get_node("%Title") as Control
	var resource: Control = shell.get_node("%ResourcePreview") as Control
	var runes: Control = shell.get_node("%RunePreview") as Control
	var resource_rect: Rect2 = resource.get_global_rect()
	if title.get_global_rect().intersects(resource_rect) or resource_rect.intersects(runes.get_global_rect()):
		failures.append("%s: shell sections overlap." % viewport)
	if tree.root.size != viewport:
		failures.append("Requested %s, got %s." % [viewport, tree.root.size])
	if not capture_dir.is_empty():
		await RenderingServer.frame_post_draw
		var file_path: String = capture_dir.path_join("shell-%dx%d.png" % [viewport.x, viewport.y])
		if tree.root.get_texture().get_image().save_png(file_path) != OK:
			failures.append("Could not save %s." % file_path)
	print("Checked portrait layout at %dx%d." % [viewport.x, viewport.y])


func _capture_directory() -> String:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--capture-dir="):
			return argument.trim_prefix("--capture-dir=")
	return ""
