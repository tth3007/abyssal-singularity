extends RefCounted

## G1–G4: real Main scene and real touch events to exercise panel lifetime.
## All saves are isolated fixture directories, no player profile reads/writes.
const MAIN: PackedScene = preload("res://scenes/main.tscn")
var tree: SceneTree
var check: Callable


func run(scene_tree: SceneTree, assertion: Callable) -> void:
	tree = scene_tree
	check = assertion
	tree.root.size = Vector2i(720, 1600)
	Input.emulate_touch_from_mouse = true
	Input.emulate_mouse_from_touch = true
	await _launch_threshold()
	await _resume_modal_and_receipts()
	await _startup_retry()


func _frames(n := 3) -> void:
	for i in range(n):
		await tree.process_frame


func _main(fixture: SaveFixture) -> Node:
	var main := MAIN.instantiate()
	main.time_source = fixture.clock
	main.save_root = fixture.directory
	main.store_override = fixture.store
	tree.root.add_child(main)
	return main


func _button(node: Node, title: String) -> Button:
	if node is Button and node.accessibility_name == title and node.is_visible_in_tree():
		return node
	for child in node.get_children():
		var found := _button(child, title)
		if found != null:
			return found
	return null


func _has_label(node: Node, title: String) -> bool:
	if node is Label and node.text == title and node.is_visible_in_tree():
		return true
	for child in node.get_children():
		if _has_label(child, title):
			return true
	return false


func _tap(button: Button) -> void:
	check.call(button != null and button.is_visible_in_tree(), "G1 actual touch target available")
	if button == null or not button.is_visible_in_tree():
		return
	var center := tree.root.get_stretch_transform() * button.get_global_rect().get_center()
	for pressed: bool in [true, false]:
		var event := InputEventScreenTouch.new()
		event.index = 0
		event.position = center
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await _frames(2)


func _balance(main: Node) -> String:
	return main.session.snapshot().sigils.kim.stones.serialize()


func _stored(fixture: SaveFixture, expected: String) -> bool:
	var record := fixture.committed()
	return record != null and record.state.sigils.kim.stones.serialize() == expected \
		and record.saved_utc_ms == fixture.clock.wall


func _seed(fixture: SaveFixture) -> bool:
	var player := fixture.player()
	player.essence = BigDecimal.parse("100000")
	return fixture.seed_save(player)


func _launch_threshold() -> void:
	var fixture := SaveFixture.new()
	check.call(_seed(fixture), "G4 seed launch test")
	fixture.clock.wall += 59_999
	var main := _main(fixture)
	await _frames()
	check.call(not main._waiting_offline and not main.status.visible, "G4 launch 59999 suppressed")
	check.call(_balance(main) == "8" and _stored(fixture, "8"), "G4 short launch persisted credit")
	main.free()
	fixture.clock.wall += 60_000
	main = _main(fixture)
	await _frames()
	check.call(main._waiting_offline and main.status.visible, "G4 launch 60000 visible")
	check.call(_balance(main) == "17" and _stored(fixture, "17"), "G4 exact boundary launch credit")
	await _tap(_button(main.status, "Nhận thưởng"))
	check.call(not main._waiting_offline and _balance(main) == "17", "G1 launch tap does not award twice")
	main.free()
	check.call(fixture.cleanup(), "G4 launch clean fixture")


func _resume(main: Node, fixture: SaveFixture, elapsed: int) -> void:
	main.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	fixture.clock.wall += elapsed
	main.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	await _frames()


func _resume_modal_and_receipts() -> void:
	var fixture := SaveFixture.new()
	check.call(_seed(fixture), "G2 seed resume test")
	var main := _main(fixture)
	await _frames()
	for which: String in ["exchange", "settings"]:
		if which == "exchange":
			main.view.open_exchange()
		else:
			main.view.open_settings()
		await _frames()
		await _resume(main, fixture, 2_000)
		var active: bool = main.view._exchange.visible if which == "exchange" else main.view._settings.visible
		check.call(active and main.view._overlay.visible and not main._waiting_offline, "G2 " + which + " preserved after 2s")
		main.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		await _frames()
		check.call(not main.view._exchange.visible and not main.view._settings.visible and not main._exiting,
			"G2 Back closes one " + which)
		var level: int = main.session.snapshot().sigils.kim.level
		await _tap(main.view._rows[0]._button)
		check.call(main.session.snapshot().sigils.kim.level == level + 1, "G2 purchase after Back " + which)
	# Start the exact threshold test with its own fresh level-1 fixture.
	main.free()
	check.call(fixture.cleanup(), "G2 modal fixture cleanup")
	fixture = SaveFixture.new()
	check.call(_seed(fixture), "G4 seed resume test")
	main = _main(fixture)
	await _frames()
	main.view.open_exchange()
	await _resume(main, fixture, 59_999)
	check.call(main.view._exchange.visible and main.view._overlay.visible and not main._waiting_offline,
		"G4 resume 59999 keeps modal")
	check.call(_balance(main) == "8" and _stored(fixture, "8"), "G4 resume 59999 durable reward")
	await _resume(main, fixture, 60_000)
	check.call(main._waiting_offline and main.status.visible and not main.view._exchange.visible,
		"G4 resume 60000 replaces exchange with offline")
	check.call(_balance(main) == "17" and _stored(fixture, "17"), "G4 resume 60000 durable reward")
	var original: LinhAnOfflineResult = main._current_receipt
	await _resume(main, fixture, 2_000)
	check.call(main._waiting_offline and main._current_receipt == original and main._receipt_queue.is_empty(),
		"G4 short resume keeps pending receipt, no new popup")
	check.call(_balance(main) == "18" and _stored(fixture, "18"), "G4 pending short credit still saved")
	await _resume(main, fixture, 60_000)
	check.call(main._current_receipt == original and main._receipt_queue.size() == 1,
		"G1 two long receipts queued")
	var before := _balance(main)
	await _tap(_button(main.status, "Nhận thưởng"))
	check.call(main._waiting_offline and main._current_receipt != original and main._receipt_queue.is_empty(),
		"G1 actual tap advances exactly one queued receipt")
	await _tap(_button(main.status, "Nhận thưởng"))
	check.call(not main._waiting_offline and not main.status.visible and _balance(main) == before,
		"G1 second actual tap closes without double award")
	OS.delay_msec(400) # H5: intentional settings open after the receipt guard.
	main.view.open_settings()
	check.call(main.view._settings.visible, "G2 settings opened after receipt guard")
	await _resume(main, fixture, 60_000)
	check.call(main._waiting_offline and not main.view._settings.visible, "G2 long resume closes settings")
	await _tap(_button(main.status, "Nhận thưởng"))
	main.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	fixture.clock.wall += 60_000
	fixture.store.fault = "write"
	var persisted := fixture.bytes()
	main.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	await _frames()
	check.call(main._recovering and _has_label(main.status, "Không thể lưu game"),
		"G3 resume recovery save title")
	for i in range(5):
		await _tap(_button(main.status, "Thử lại"))
		check.call(main._recovering and fixture.bytes() == persisted, "G1 real resume retry failure %d" % i)
	fixture.store.fault = ""
	await _tap(_button(main.status, "Thử lại"))
	check.call(not main._recovering and main._waiting_offline, "G1 real resume retry succeeds")
	await _tap(_button(main.status, "Nhận thưởng"))
	# A failed exit must display a save title and stay in game.
	fixture.store.fault = "write"
	main.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	await _frames()
	check.call(main._recovering and not main._exiting and _has_label(main.status, "Không thể lưu game"),
		"G3 exit recovery save title")
	fixture.store.fault = ""
	await _tap(_button(main.status, "Thử lại"))
	check.call(not main._recovering and not main._exiting, "G1 exit retry returns to game")
	main.free()
	check.call(fixture.cleanup(), "G1-G4 resume fixture cleanup")


func _startup_retry() -> void:
	var fixture := SaveFixture.new()
	check.call(_seed(fixture), "G1 seed startup retry")
	fixture.store.fault = "write"
	var persisted := fixture.bytes()
	var main := _main(fixture)
	await _frames()
	check.call(main._recovering and _has_label(main.status, "Không thể mở game"),
		"G3 startup recovery open title")
	for i in range(5):
		await _tap(_button(main.status, "Thử lại"))
		check.call(main._recovering and fixture.bytes() == persisted, "G1 startup retry failure %d" % i)
	fixture.store.fault = ""
	await _tap(_button(main.status, "Thử lại"))
	check.call(not main._recovering and main.view != null, "G1 actual startup retry succeeds")
	main.free()
	check.call(fixture.cleanup(), "G1 startup fixture cleanup")
