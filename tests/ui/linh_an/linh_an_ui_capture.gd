extends SceneTree

## Developer visual harness. No saves; snapshot via the actual Godot viewport.
const VIEW: PackedScene = preload("res://scenes/ui/linh_an/linh_an_view.tscn")


func _initialize() -> void:
	call_deferred("_run")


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
		var view := VIEW.instantiate() as LinhAnView
		root.add_child(view)
		view.bind(fixture.adapter())
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		var main_file := "%s/linh-an-%d-vi.png" % [path, dimensions.y]
		var image := root.get_texture().get_image()
		if image == null or image.is_empty():
			printerr("Viewport renderer unavailable; no capture")
			quit(1)
			return
		assert(image.save_png(main_file) == OK)
		view.open_exchange()
		await process_frame
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png("%s/doi-thach-%d-vi.png" % [path, dimensions.y]) == OK)
		root.remove_child(view)
		view.free()
	quit()
