class_name LinhAnQaView
extends Control

## QA-only modal. The parent owns the single live QA session and navigation.
## On offline_simulated, dismiss GM then consume the session's ordinary
## committed offline receipt. Production Main never instantiates this view.
signal close_requested
signal state_changed
signal offline_simulated

const THEME: Theme = preload("res://resources/themes/dark_fantasy.tres")
const QA_ICON: Texture2D = preload("res://assets/ui/qa/gm_tool_crystal.png")
const GOLD := Color("#ebc276")
const MUTED := Color("#b3a3c7")
const RED := Color("#ff8589")
const GREEN := Color("#b5ee79")
const TAB_NAMES := ["Kịch bản", "Tài nguyên", "Ấn & thời gian"]
const DRAG_DEADZONE := 6.0

var _session: LinhAnQaSession
var _config: LinhAnConfig
var _tab := 0
var _scroll: ScrollContainer
var _content: LinhAnQaBody
var _status: Label
var _tabs: Array[Button] = []
var _question: Control
var _touch := -1
var _mouse := false
var _dragged := false
var _origin := Vector2.ZERO
var _scale := Vector2.ONE
var _action_blocked := false
var _field: LineEdit
var _field_scroll_start := 0
var _field_previous_focus: Control
var _field_previous_caret := 0
var _field_previous_selection := Vector2i(-1, -1)


func bind(config: LinhAnConfig, session: LinhAnQaSession) -> void:
	_config = config
	_session = session
	if is_node_ready():
		_build()


func _ready() -> void:
	theme = THEME
	mouse_filter = Control.MOUSE_FILTER_STOP
	if _session != null:
		_build()


func _build() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_tabs.clear()
	_question = null
	var backing := ColorRect.new()
	backing.color = Color(0.035, 0.02, 0.08, 0.84)
	backing.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backing)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 7)
	add_child(margin)
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"SettingsPanel"
	margin.add_child(panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 6)
	panel.add_child(layout)

	var heading := HBoxContainer.new()
	heading.custom_minimum_size.y = 44
	heading.add_theme_constant_override("separation", 8)
	layout.add_child(heading)
	var icon := TextureRect.new()
	icon.texture = QA_ICON
	icon.custom_minimum_size = Vector2(30, 30)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	heading.add_child(icon)
	var title := LinhAnQaSkin.label("GM", 18)
	title.theme_type_variation = &"PageHeading"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	var qa := LinhAnQaSkin.label("QA V3", 12, GOLD)
	heading.add_child(qa)
	LinhAnQaSkin.rule(layout)

	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 4)
	layout.add_child(tabs)
	for index in TAB_NAMES.size():
		var button := LinhAnQaSkin.button(TAB_NAMES[index], &"RuneBuyMode", 11)
		button.toggle_mode = true
		button.pressed.connect(_switch_tab.bind(index))
		tabs.add_child(button)
		_tabs.append(button)
	LinhAnQaSkin.rule(layout)

	_scroll = ScrollContainer.new()
	_scroll.name = "GMBody"
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_scroll.scroll_deadzone = int(DRAG_DEADZONE)
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	layout.add_child(_scroll)
	_content = LinhAnQaBody.new()
	_content.configure(_config, _session, _can_act)
	_content.result.connect(_result)
	_content.status_requested.connect(_set_status)
	_content.offline_simulated.connect(func() -> void: offline_simulated.emit())
	_scroll.add_child(_content)
	LinhAnQaSkin.rule(layout)
	_status = LinhAnQaSkin.label("", 11, MUTED)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.custom_minimum_size.y = 30
	layout.add_child(_status)

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 7)
	layout.add_child(footer)
	var reset := LinhAnQaSkin.button("Reset QA", &"RuneDetailAction", 12)
	reset.add_theme_color_override("font_color", RED)
	reset.pressed.connect(_show_reset)
	footer.add_child(reset)
	var close := LinhAnQaSkin.button("Đóng GM", &"RuneDetailAction", 12)
	close.pressed.connect(func() -> void:
		if _can_act():
			close_requested.emit()
	)
	footer.add_child(close)
	_switch_tab(_tab)


func _switch_tab(index: int) -> void:
	if not _can_act():
		_sync_tabs()
		return
	_tab = index
	_sync_tabs()
	_scroll.scroll_vertical = 0
	_status.text = ""
	_content.show_tab(index)


func _sync_tabs() -> void:
	# Native toggle state can change before pressed even if the gesture guard
	# rejects the tab change. The view's actual tab is authoritative.
	for i in _tabs.size():
		_tabs[i].set_pressed_no_signal(i == _tab)


func _result(ok: bool) -> void:
	if ok:
		_set_status("Đã lưu QA.", GREEN)
		_content.refresh()
		state_changed.emit()
	else:
		_set_status("Không thể áp dụng. Kiểm tra dữ liệu hoặc trạng thái lưu.", RED)


func _set_status(text: String, color: Color) -> void:
	_status.text = text
	_status.add_theme_color_override("font_color", color)


func _show_reset() -> void:
	if not _can_act():
		return
	var focus := get_viewport().gui_get_focus_owner()
	if focus != null:
		focus.release_focus()
	_question = ColorRect.new()
	(_question as ColorRect).color = Color(0.015, 0.01, 0.04, 0.82)
	_question.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_question)
	_question.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_question.add_child(center)
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"SettingsPanel"
	panel.custom_minimum_size.x = 284
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	box.add_child(LinhAnQaSkin.label("Reset QA?", 16, GOLD))
	box.add_child(LinhAnQaSkin.wrap("Đặt lại riêng save QA V3 về Kim Ấn cấp 1 và 10 Tinh Hoa. Save thật không đổi."))
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 6)
	box.add_child(actions)
	var cancel := LinhAnQaSkin.button("Hủy", &"RuneDetailAction", 12)
	cancel.pressed.connect(_dismiss_reset)
	actions.add_child(cancel)
	var confirm := LinhAnQaSkin.button("Reset QA", &"RuneDetailAction", 12)
	confirm.add_theme_color_override("font_color", RED)
	confirm.pressed.connect(func() -> void:
		if not _action_blocked and not _dragged and _question != null:
			_dismiss_reset()
			_result(_session.reset_qa())
	)
	actions.add_child(confirm)
	cancel.grab_focus()


func _dismiss_reset() -> void:
	if _question != null:
		remove_child(_question)
		_question.queue_free()
		_question = null


## Parent navigation calls this once. Confirmation is the top layer.
func handle_back() -> bool:
	if not is_visible_in_tree():
		return false
	if _action_blocked:
		return true
	if _question != null:
		_dismiss_reset()
	else:
		close_requested.emit()
	return true


## Catch drag before native pressed fires. A tap is allowed only while
## the viewport-space pointer stays within the logical 6 px threshold.
func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		if event.pressed and _touch < 0:
			_touch = event.index
			# Godot may emit the emulated mouse press before this touch.
			# Keep the pre-press field state captured by that initial event.
			if not _mouse:
				_begin(event.position)
		elif event.index == _touch:
			_move(event.position)
			if event.canceled:
				_dragged = true
			_touch = -1
	elif event is InputEventScreenDrag and event.index == _touch:
		_move(event.position)
		_scroll_from_field(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and _touch < 0:
			_mouse = true
			_begin(event.position)
		elif not event.pressed and _mouse:
			_move(event.position)
			_mouse = false
	elif event is InputEventMouseMotion and _mouse:
		_move(event.position)
		_scroll_from_field(event.position)
	elif event is InputEventMouseMotion and _touch >= 0 and _field != null and _dragged:
		# A touch may also emit mouse motion. Do not duplicate the scroll or
		# turn the same physical drag into a text-selection gesture.
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept") and _touch < 0 and not _mouse:
		_dragged = false


func _begin(point: Vector2) -> void:
	_origin = point
	_scale = get_global_transform_with_canvas().get_scale().abs()
	_dragged = false
	_field = null
	if _scroll == null or _question != null or not _scroll.get_global_rect().has_point(point):
		return
	for node in _content.find_children("*", "LineEdit", true, false):
		var input := node as LineEdit
		if input.is_visible_in_tree() and input.get_global_rect().has_point(point):
			_field = input
			_field_scroll_start = _scroll.scroll_vertical
			_field_previous_focus = get_viewport().gui_get_focus_owner()
			_field_previous_caret = input.caret_column
			_field_previous_selection = Vector2i(input.get_selection_from_column(), input.get_selection_to_column()) if input.has_selection() else Vector2i(-1, -1)
			break


func _scroll_from_field(point: Vector2) -> void:
	if not is_instance_valid(_field) or not _dragged:
		return
	# LineEdit consumes drag input before it reaches ScrollContainer. Only
	# gestures that begin over a field need this explicit scroll route.
	_scroll.scroll_vertical = _field_scroll_start + roundi((_origin.y - point.y) / _scale.y)
	_field.caret_column = _field_previous_caret
	if _field_previous_selection.x >= 0:
		_field.select(_field_previous_selection.x, _field_previous_selection.y)
	else:
		_field.deselect()
	# A tap retains native focus, keyboard, caret and editing. A drag should
	# not change which field was focused before the gesture.
	if is_instance_valid(_field_previous_focus):
		_field_previous_focus.grab_focus()
	elif _field.has_focus():
		_field.release_focus()
	get_viewport().set_input_as_handled()


func _move(point: Vector2) -> void:
	if ((point - _origin) / _scale).length() >= DRAG_DEADZONE:
		_dragged = true


func _can_act() -> bool:
	return _session != null and not _session.paused and not _action_blocked and not _dragged and _question == null


func set_action_blocked(blocked: bool) -> void:
	_action_blocked = blocked


func refresh() -> void:
	if _content != null:
		_content.refresh()
