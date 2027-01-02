extends SceneTree

## Integrated real Main Godot rendering harness. Run with a display/renderer, a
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
			or not fixture.session.set_stones("moc", "1500") or not fixture.session.suspend():
		printerr("Cannot prepare isolated QA fixture.")
		quit(1)
		return
	# Close preparation session, then let Main own the same single QA save.
	var main := preload("res://scenes/main.tscn").instantiate()
	main.qa_profile = true
	main.save_root = fixture.directory
	main.time_source = fixture.clock
	main.store_override = LinhAnQaStore.new(fixture.config, fixture.directory)
	root.add_child(main)
	if not main.session is LinhAnQaSession:
		printerr("Cannot open QA GM from real Main.")
		quit(1)
		return
	var names := ["kich-ban", "tai-nguyen", "an-thoi-gian"]
	for dimensions: Vector2i in [Vector2i(720, 1600), Vector2i(720, 1280)]:
		root.size = dimensions
		main.view.open_settings()
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		if not _capture(folder.path_join("gm-settings-%d-vi.png" % dimensions.y)):
			quit(1)
			return
		main._open_gm()
		var view: LinhAnQaView = main.gm
		if view == null:
			printerr("Cannot mount GM from Settings.")
			quit(1)
			return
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
		main._close_gm()
	main.free()
	if not fixture.cleanup():
		printerr("Cannot clean isolated QA capture fixture.")
		quit(1)
		return
	quit(0)


func _capture(path: String) -> bool:
	var image := root.get_texture().get_image()
	return image != null and not image.is_empty() and image.get_size() == root.size and image.save_png(path) == OK
