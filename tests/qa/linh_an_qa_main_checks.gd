extends SceneTree

## Real Main integration. No reads/writes to player paths: every Main has
## an injected clock, store and unique isolated test directory.
const MAIN = preload("res://scenes/main.tscn")
var _checks := 0
var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, label: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		printerr("FAIL: ", label)


func _frames(count := 3) -> void:
	for i in count:
		await process_frame


func _button(node: Node, title: String) -> Button:
	for child in node.get_children():
		if child is Button and child.is_visible_in_tree() and child.accessibility_name == title:
			return child
		var found := _button(child, title)
		if found != null:
			return found
	return null


func _tap(button: Button) -> void:
	_check(button != null and button.is_visible_in_tree(), "visible actual touch target")
	if button == null or not button.is_visible_in_tree():
		return
	var center := root.get_stretch_transform() * button.get_global_rect().get_center()
	for pressed: bool in [true, false]:
		var event := InputEventScreenTouch.new()
		event.index = 0
		event.position = center
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await _frames(2)


func _main(directory: String, clock: TimeSource, store: LinhAnStore, qa: bool) -> Node:
	var main := MAIN.instantiate()
	main.save_root = directory
	main.qa_profile = qa
	main.time_source = clock
	main.store_override = store
	root.add_child(main)
	return main


func _open_gm(main: Node) -> void:
	await _tap(_button(main.view, "Cài đặt"))
	await _tap(_button(main.view, "GM QA"))
	await _frames()
	_check(main.gm != null and main.gm.is_visible_in_tree(), "GM mounted from Settings")


func _run() -> void:
	Input.emulate_touch_from_mouse = true
	Input.emulate_mouse_from_touch = true
	root.size = Vector2i(720, 1600)
	var f := LinhAnQaFixture.new()
	var real := LinhAnStore.new(f.config, false, f.directory)
	real.read()
	_check(real.write(LinhAnState.new(f.config), f.clock.wall), "real isolated seed")
	var real_path := f.directory.path_join("real").path_join(LinhAnStore.PRIMARY)
	var main := _main(f.directory, f.clock, real, false)
	await _frames()
	_check(not main.session is LinhAnQaSession, "default real session ordinary")
	await _tap(_button(main.view, "Cài đặt"))
	_check(_button(main.view, "GM QA") == null, "real settings no GM icon")
	main._open_gm()
	_check(main.gm == null, "direct real GM intent rejected")
	main.free()
	var real_bytes := FileAccess.get_file_as_bytes(real_path)
	main = _main(f.directory, f.clock, f.store, true)
	await _frames()
	_check(main.session is LinhAnQaSession, "QA uses single special session")
	var original: LinhAnQaSession = main.session
	await _open_gm(main)
	if main.gm == null:
		quit(1)
		return
	_check(main.gm._session == original, "GM and gameplay same live session")
	for dimensions: Vector2i in [Vector2i(720, 1600), Vector2i(720, 1280)]:
		root.size = dimensions
		for tab in range(3):
			await _tap(main.gm._tabs[tab])
			_check(main.gm._tab == tab and main.gm.size.x == 320, "real integrated GM tab")
			_check(main.gm._scroll.size.y > 200, "integrated scroll fits")
	main.gm._switch_tab(1)
	await _frames()
	var row: LinhAnQaWalletRow = main.gm._content._wallet_rows[""]
	row._input.text = "100000"
	row._update_button()
	await _tap(row._apply)
	_check(original.snapshot().essence.serialize() == "100000", "GM committed to gameplay")
	_check(f.committed().state.essence.serialize() == "100000", "GM save durable")
	_check(not main._intent("upgrade", "kim", 1), "game blocked behind GM")
	main.gm._show_reset()
	main._handle_back()
	_check(main.gm != null and main.gm._question == null, "back cancels only reset")
	main._handle_back()
	await _frames()
	_check(main.gm == null and main.session == original and not main.view._blocking, "back closes GM only")
	_check(main._intent("upgrade", "kim", 1), "normal action uses same QA session")
	await _open_gm(main)
	main.gm._switch_tab(2)
	await _frames()
	var before := original.snapshot().sigils.kim.stones
	f.store.fault = "write"
	main.gm._content._advance_time(300000, true)
	await _frames()
	_check(main.gm != null and not main._waiting_offline, "failed offline action no receipt")
	_check(original.snapshot().sigils.kim.stones.compare(before) == 0, "failed action no gain")
	_check(original.take_offline_result() == null, "failed action no published receipt")
	f.store.fault = ""
	main.gm._content._advance_time(300000, true)
	# A second queued action cannot consume/add another offline receipt.
	main.gm._content._advance_time(300000, true)
	await _frames()
	_check(main.gm == null and main._waiting_offline and main.status.visible, "GM offline opens normal receipt")
	var receipt: LinhAnOfflineResult = main._current_receipt
	var after := original.snapshot().sigils.kim.stones
	_check(receipt != null and receipt.elapsed_ms == 300000 and receipt.stones.kim.compare(after.subtract(before)) == 0, "exact committed offline receipt")
	_check(f.committed().state.sigils.kim.stones.compare(after) == 0, "receipt gain durable")
	_check(original.take_offline_result() == null, "receipt consumed once")
	main._handle_back()
	_check(main._waiting_offline, "back cannot dismiss offline")
	await _tap(_button(main.status, "Nhận thưởng"))
	_check(not main._waiting_offline and original.snapshot().sigils.kim.stones.compare(after) == 0, "ack no double gain")
	OS.delay_msec(400) # H5: an intentional new settings tap after the dismissal guard.
	await _open_gm(main)
	main.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	f.clock.wall += 59999
	main.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	await _frames()
	_check(main.gm != null and not main._waiting_offline, "short resume preserves GM")
	main.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	f.clock.wall += 60000
	main.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	await _frames()
	_check(main.gm == null and main._waiting_offline, "long resume closes GM before receipt")
	await _tap(_button(main.status, "Nhận thưởng"))
	OS.delay_msec(400)
	await _open_gm(main)
	main.gm._show_reset()
	var buttons: Array[Node] = main.gm._question.find_children("*", "Button", true, false)
	await _tap(buttons[1])
	_check(main.gm != null and original.snapshot().essence.serialize() == "10", "confirmed reset same QA session")
	_check(f.committed().state.sigils.kim.level == 1 and f.committed().state.sigils.kim.stones.serialize() == "0", "reset durable fresh state")
	_check(FileAccess.get_file_as_bytes(real_path) == real_bytes, "isolated real untouched by every GM action")
	main.free()
	_check(f.cleanup(), "isolated fixture cleaned")
	if _failures:
		quit(1)
	else:
		print("R7 integrated Main PASS: %d checks" % _checks)
		quit(0)
