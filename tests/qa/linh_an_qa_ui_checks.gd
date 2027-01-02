extends SceneTree

var _checks := 0
var _failures := 0
var _changes := 0
var _closes := 0
var _offline := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, label: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		printerr("FAIL: ", label)


func _run() -> void:
	Input.emulate_touch_from_mouse = true
	Input.emulate_mouse_from_touch = true
	root.content_scale_size = Vector2i(320, 568)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	var fixture := LinhAnQaFixture.new()
	_check(fixture.session.start(), "QA session started")
	var view := LinhAnQaView.new()
	view.bind(fixture.config, fixture.session)
	root.add_child(view)
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	view.state_changed.connect(func() -> void: _changes += 1)
	view.close_requested.connect(func() -> void: _closes += 1)
	view.offline_simulated.connect(func() -> void: _offline += 1)

	for dimensions: Vector2i in [Vector2i(720, 1600), Vector2i(720, 1280)]:
		root.size = dimensions
		for tab in range(3):
			view._switch_tab(tab)
			await process_frame
			await process_frame
			_check(view._tabs.size() == 3 and view._tabs[tab].button_pressed, "tab chosen")
			_check(view.size.x == 320.0, "320 logical width")
			_check(view._scroll.size.x <= 320 and view._scroll.size.y > 200, "scroll body fits")
			_check(view._scroll.get_global_rect().end.y < view.size.y - 75, "status/footer pinned")
			_check_controls(view, view.size.x)
			if tab == 2:
				var icons := view._content.find_children("SigilIcon", "TextureRect", true, false)
				_check(icons.size() == 9, "N3 all sigils have fixed icons")
				for icon: TextureRect in icons:
					_check(icon.size.x >= 22 and icon.size.y >= 22 and icon.texture != null, "N3 icon ≥22 px including Thời Không")
		# A drag over either the active or inactive tab must leave exactly
		# one visual selection, agreeing with the content, at both sizes.
		for index in [2, 0]:
			await _gesture(view._tabs[index], 12)
			_check(view._tab == 2 and _selected_tabs(view) == [2], "N1 drag preserves selected tab")
		await _gesture(view._tabs[1], 0)
		_check(view._tab == 1 and _selected_tabs(view) == [1], "N1 ordinary tap selects only one tab")
	view._switch_tab(1)
	await process_frame
	await process_frame
	var rows := view._content._wallet_rows
	_check(rows.size() == 10, "essence and all nine stones")
	for id in rows:
		_check(rows[id]._input.text.is_empty() and rows[id]._input.placeholder_text.is_empty(), "empty input")
		_check(rows[id]._apply.disabled, "empty input cannot apply")
	_check(not rows["moc"]._input.editable, "locked input disabled")
	var kim: LinhAnQaWalletRow = rows["kim"]
	var essence: LinhAnQaWalletRow = rows[""]
	essence._input.text = "12345"
	# The touch must start directly over an editable LineEdit rather than
	# the row title or purchase button. Preserve input/caret/focus.
	for drag: float in [12.0, 100.0]:
		view._scroll.scroll_vertical = 0
		await process_frame
		essence._input.grab_focus()
		essence._input.caret_column = 3
		var changes := _changes
		await _gesture(essence._input, drag)
		_check(view._scroll.scroll_vertical > 0, "N2 drag beginning on input scrolls")
		_check(_changes == changes and essence._input.text == "12345", "N2 drag does not edit or commit")
		_check(essence._input.has_focus() and essence._input.caret_column == 3, "N2 focused field preserves caret/focus")
	view._scroll.scroll_vertical = 0
	await process_frame
	essence._input.release_focus()
	await _gesture(essence._input, 100)
	_check(view._scroll.scroll_vertical > 0 and not essence._input.has_focus(), "N2 unfocused field drag scrolls without focus")
	_check(essence._input.text == "12345", "N2 unfocused drag preserves text")
	view._scroll.scroll_vertical = 0
	await process_frame
	await _gesture(rows["moc"]._input, 100)
	_check(view._scroll.scroll_vertical > 0 and not rows["moc"]._input.editable, "N2 locked field can scroll without editing")
	view._scroll.scroll_vertical = 0
	await process_frame
	await _gesture(essence._input, 0)
	_check(essence._input.has_focus(), "N2 simple tap focuses field")
	essence._input.clear()
	var key := InputEventKey.new()
	key.pressed = true
	key.unicode = 53
	key.keycode = KEY_5
	Input.parse_input_event(key)
	Input.flush_buffered_events()
	await process_frame
	_check(essence._input.text == "5", "N2 focused input still types")
	essence.clear_input()
	kim._input.text = "9007199254740993"
	kim._update_button()
	_check(not kim._apply.disabled, "valid input enables row action")
	for drag: float in [12.0, 20.0, 100.0]:
		view._scroll.scroll_vertical = 0
		await process_frame
		var before := _changes
		await _gesture(kim._apply, drag)
		_check(_changes == before, "drag no QA edit %d" % drag)
		_check(view._scroll.scroll_vertical > 0, "drag scrolls %d" % drag)
	view._scroll.scroll_vertical = 0
	await process_frame
	var before := _changes
	await _gesture(kim._apply, 0)
	_check(_changes == before + 1, "tap applies exactly once")
	_check(fixture.committed().state.sigils["kim"].stones.serialize() == "9007199254740993",
		"exact input from UI")
	_check(kim._input.text.is_empty() and kim._apply.disabled, "success clears input")
	kim._input.text = "0"
	kim._update_button()
	view._show_reset()
	_check(view._question != null, "reset asks confirmation")
	before = _changes
	kim._apply.pressed.emit()
	_check(_changes == before, "blocked stale action during confirmation")
	_check(view.handle_back() and view._question == null and _closes == 0, "back closes one layer")
	view._switch_tab(0)
	await process_frame
	var scenario := view._content.find_children("*", "Button", true, false)
	var all_open: Button = scenario[0]
	await _gesture(all_open, 0)
	_check(fixture.session.snapshot().sigils["thoi_khong"].level == 1, "scenario opens all")
	view._switch_tab(2)
	await process_frame
	var body := view._content
	body._level.text = "49"
	body._ascension.text = "1"
	body._update_progress_button()
	before = _changes
	body._progress_apply.pressed.emit()
	_check(_changes == before, "invalid progress blocked")
	body._level.text = "50"
	body._update_progress_button()
	body._progress_apply.pressed.emit()
	_check(_changes == before + 1, "valid progress")
	_check(fixture.committed().state.sigils["kim"].ascensions == 1, "TH persisted")
	body._advance_time(300000, true)
	_check(_offline == 1, "offline test signal")
	view._show_reset()
	var confirm_buttons := view._question.find_children("*", "Button", true, false)
	confirm_buttons[1].pressed.emit()
	_check(fixture.committed().state.essence.serialize() == "10", "confirmed reset")
	_check(fixture.committed().state.sigils["thoi_khong"].level == 0, "confirmed fresh state")
	_check(view.handle_back() and _closes == 1, "back closes GM alone")
	_check(fixture.cleanup(), "clean test root")
	root.remove_child(view)
	view.free()
	if _failures > 0 or _checks == 0:
		printerr("%d failed / %d R7 GM UI checks" % [_failures, _checks])
		quit(1)
	else:
		print("R7 GM UI PASS: %d checks" % _checks)
		quit(0)


func _check_controls(node: Node, width: float) -> void:
	if node is Button and node.is_visible_in_tree():
		_check(node.size.y >= 44, "button touch target " + node.text)
		_check(node.get_global_rect().position.x >= 0 and node.get_global_rect().end.x <= width + 0.1,
			"button horizontal bounds " + node.text)
	if node is LineEdit and node.is_visible_in_tree():
		_check(node.size.y >= 44, "input touch target")
		_check(node.get_global_rect().end.x <= width + 0.1, "input horizontal bounds")
	for child in node.get_children():
		_check_controls(child, width)


func _selected_tabs(view: LinhAnQaView) -> Array[int]:
	var selected: Array[int] = []
	for i in view._tabs.size():
		if view._tabs[i].button_pressed:
			selected.append(i)
	return selected


func _gesture(button: Control, drag: float) -> void:
	var transform_ := root.get_stretch_transform()
	var origin := transform_ * button.get_global_rect().get_center()
	var finish := origin
	var touch := InputEventScreenTouch.new()
	touch.index = 0
	touch.position = origin
	touch.pressed = true
	Input.parse_input_event(touch)
	Input.flush_buffered_events()
	await process_frame
	if drag > 0:
		for step in range(1, 4):
			var current := origin - Vector2(0, drag * transform_.y.y * step / 3.0)
			var moved := InputEventScreenDrag.new()
			moved.index = 0
			moved.position = current
			moved.relative = current - finish
			moved.velocity = Vector2(0, -300)
			Input.parse_input_event(moved)
			Input.flush_buffered_events()
			finish = current
			await process_frame
	var release := InputEventScreenTouch.new()
	release.index = 0
	release.position = finish
	release.pressed = false
	Input.parse_input_event(release)
	Input.flush_buffered_events()
	await process_frame
	await process_frame
