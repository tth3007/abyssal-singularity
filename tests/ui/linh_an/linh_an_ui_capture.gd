extends SceneTree

## CI visual capture uses the real Main scene, R4 session, and isolated QA saves.
const MAIN: PackedScene = preload("res://scenes/main.tscn")


func _initialize() -> void:
	call_deferred("_run")


func _capture(path: String, screen: String, dimensions: Vector2i) -> bool:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image == null or image.is_empty() or image.get_size() != dimensions:
		printerr("Viewport failed capture: ", screen, " / ", dimensions)
		return false
	return image.save_png("%s/%s-%d-vi.png" % [path, screen, dimensions.y]) == OK


func _main(save_root: String, clock: SaveFixture.Clock, store_override: LinhAnStore = null) -> Node:
	var main := MAIN.instantiate()
	main.save_root = save_root
	main.qa_profile = true
	main.time_source = clock
	main.store_override = store_override
	root.add_child(main)
	return main


func _cleanup(directory: String) -> void:
	var profile := directory.path_join("qa")
	for file in DirAccess.get_files_at(profile):
		DirAccess.remove_absolute(profile.path_join(file))
	DirAccess.remove_absolute(profile)
	DirAccess.remove_absolute(directory)


func _run() -> void:
	if DisplayServer.get_name().to_lower() == "headless":
		printerr("Visual capture requires a real renderer (e.g. a local Xvfb display).")
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	var path := args[0] if not args.is_empty() else "/tmp"
	root.content_scale_size = Vector2i(320, 568)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	for dimensions: Vector2i in [Vector2i(720, 1600), Vector2i(720, 1280)]:
		root.size = dimensions
		var fixture := LinhAnUIFixture.new()
		fixture.sample()
		var clock := SaveFixture.Clock.new()
		var directory := "user://r6-capture-%d-%d" % [OS.get_process_id(), dimensions.y]
		var store := LinhAnStore.new(fixture.config, true, directory)
		store.read()
		if not store.write(fixture.game.state, clock.wall):
			printerr("Cannot seed isolated QA capture")
			quit(1)
			return
		var main := _main(directory, clock)
		if main.view == null or not await _capture(path, "linh-an", dimensions):
			quit(1)
			return
		main.view.open_exchange()
		if not await _capture(path, "doi-thach", dimensions):
			quit(1)
			return
		main.view.close_popup()
		main.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		clock.wall += 3_600_000
		main.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
		if not main._waiting_offline or not await _capture(path, "offline", dimensions):
			printerr("Offline receipt missing")
			quit(1)
			return
		main._acknowledge_offline()
		main.free()
		var fault_store := SaveFixture.FaultStore.new(fixture.config, true, directory)
		var resume_main := _main(directory, clock, fault_store)
		resume_main.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		clock.wall += 60_000
		fault_store.fault = "write"
		resume_main.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
		if not resume_main._recovering or not await _capture(path, "save-recovery-resume", dimensions):
			printerr("Resume recovery screen missing")
			quit(1)
			return
		resume_main.free()
		var profile := directory.path_join("qa")
		for slot: String in [LinhAnStore.PRIMARY, LinhAnStore.BACKUP]:
			var file := FileAccess.open(profile.path_join(slot), FileAccess.WRITE)
			file.store_string("deliberately corrupt isolated fixture")
			file.close()
		var bad := _main(directory, clock)
		if not bad._recovering or not await _capture(path, "save-recovery", dimensions):
			printerr("Recovery screen missing")
			quit(1)
			return
		bad.free()
		_cleanup(directory)
	quit()
