extends SceneTree

## Standalone real Godot rendering harness. Run with a display/renderer, a
## fresh XDG data root, and one explicit output directory after --.
func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if DisplayServer.get_name().to_lower() == "headless" or args.size() != 1:
		printerr("GM capture requires a renderer and one output directory.")
		quit(1)
		return
	var folder := args[0]
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		printerr("Cannot create screenshot directory.")
		quit(1)
		return
	root.content_scale_size = Vector2i(320, 568)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	var fixture := LinhAnQaFixture.new()
	if not fixture.session.start() or not fixture.session.set_essence("13996800.5") \
			or not fixture.session.set_progress("kim", 50, 1) \
			or not fixture.session.set_progress("moc", 42, 0) \
			or not fixture.session.set_progress("thuy", 25, 0) \
			or not fixture.session.set_stones("kim", "3000") \
			or not fixture.session.set_stones("moc", "1500"):
		printerr("Cannot prepare isolated QA fixture.")
		quit(1)
		return
	var view := LinhAnQaView.new()
	view.bind(fixture.config, fixture.session)
	root.add_child(view)
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var names := ["kich-ban", "tai-nguyen", "an-thoi-gian"]
	for dimensions: Vector2i in [Vector2i(720, 1600), Vector2i(720, 1280)]:
		root.size = dimensions
		for tab in names.size():
			view._switch_tab(tab)
			await process_frame
			await process_frame
			await RenderingServer.frame_post_draw
			if not _capture(folder.path_join("gm-%s-%d-vi.png" % [names[tab], dimensions.y])):
				quit(1)
				return
		view._show_reset()
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		if not _capture(folder.path_join("gm-reset-%d-vi.png" % dimensions.y)):
			quit(1)
			return
		view._dismiss_reset()
	root.remove_child(view)
	view.free()
	if not fixture.cleanup():
		printerr("Cannot clean isolated QA capture fixture.")
		quit(1)
		return
	quit(0)


func _capture(path: String) -> bool:
	var image := root.get_texture().get_image()
	return image != null and not image.is_empty() and image.save_png(path) == OK
