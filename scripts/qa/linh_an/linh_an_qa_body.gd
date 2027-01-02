class_name LinhAnQaBody
extends VBoxContainer

## Standalone GM tabs, not a second game/session. All commands go to the QA
## session provided by the feature owner. Parent handles modal guards/status.
signal result(ok: bool)
signal status_requested(text: String, color: Color)
signal offline_simulated

const ESSENCE: Texture2D = preload("res://assets/ui/concept/essence.png")
const GOLD := Color("#ebc276")
const MUTED := Color("#b3a3c7")
const RED := Color("#ff8589")
const TIMES := [300_000, 3_600_000, 28_800_000]
const TIME_NAMES := ["5 phút", "1 giờ", "8 giờ"]

var _session: LinhAnQaSession
var _config: LinhAnConfig
var _guard: Callable
var _selected := ""
var _wallet_rows: Dictionary[String, LinhAnQaWalletRow] = {}
var _level: LineEdit
var _ascension: LineEdit
var _progress: Label
var _progress_apply: Button


func configure(config: LinhAnConfig, session: LinhAnQaSession, guard: Callable) -> void:
	_config = config
	_session = session
	_guard = guard
	_selected = config.initial_sigil
	add_theme_constant_override("separation", 6)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_PASS


func show_tab(index: int) -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_wallet_rows.clear()
	_level = null
	_ascension = null
	_progress = null
	_progress_apply = null
	match index:
		0: _build_scenarios()
		1: _build_wallet()
		2: _build_sigil_time()


func _build_scenarios() -> void:
	self.add_child(LinhAnQaSkin.label("Kịch bản kiểm thử", 14, GOLD))
	self.add_child(LinhAnQaSkin.wrap("Các thao tác chỉ dùng save QA V3 đang chơi."))
	_add_action("Mở đủ 9 Ấn", _session.open_all_sigils)
	self.add_child(LinhAnQaSkin.wrap("Chỉ mở các Ấn chưa mở ở cấp 1; giữ nguyên tiến trình đang có."))
	LinhAnQaSkin.rule(self)
	_add_action("Chuẩn bị Kim Ấn Thăng Hoa", _session.prepare_kim_ascension)
	self.add_child(LinhAnQaSkin.wrap("Đưa Kim Ấn đến trần cấp hiện tại và bổ sung đúng tài nguyên cần. Không tự Thăng Hoa."))
	LinhAnQaSkin.rule(self)


func _build_wallet() -> void:
	self.add_child(LinhAnQaSkin.label("Tài nguyên QA", 14, GOLD))
	_add_wallet_row("", "Tinh Hoa", "Tinh Hoa", ESSENCE)
	for definition in _config.sigils:
		LinhAnQaSkin.rule(self)
		var texture := load("res://assets/v3/linh_an/stones/" + definition.id + ".png") as Texture2D
		_add_wallet_row(definition.id, definition.stone_short_vi, definition.stone_name_vi, texture)
	refresh()


func _add_wallet_row(id: String, short_name: String, full_name: String, icon: Texture2D) -> void:
	var row := LinhAnQaWalletRow.new()
	self.add_child(row)
	row.setup(id, short_name, full_name, icon)
	_wallet_rows[id] = row
	row.submit_requested.connect(_set_resource)


func _set_resource(id: String, value: String) -> void:
	if not _guard.call():
		return
	var ok := _session.set_essence(value) if id == "" else _session.set_stones(id, value)
	if ok:
		_wallet_rows[id].clear_input()
	result.emit(ok)


func _build_sigil_time() -> void:
	self.add_child(LinhAnQaSkin.label("Chọn Linh Ấn", 14, GOLD))
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	grid.mouse_filter = Control.MOUSE_FILTER_PASS
	self.add_child(grid)
	var group := ButtonGroup.new()
	for definition in _config.sigils:
		var button := LinhAnQaSkin.button("", &"RuneBuyMode", 10)
		button.accessibility_name = definition.name_vi
		button.tooltip_text = definition.name_vi
		# Render a full nine-sliced bevel behind the fixed icon/text stack.
		# The old compact RuneBuyMode StyleBox intentionally shrinks its frame.
		var frame := Panel.new()
		frame.name = "SigilTileFrame"
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(frame)
		frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		frame.offset_top = 1
		frame.offset_bottom = -1
		LinhAnUISkin.panel_art(frame, LinhAnUISkin.GLOW if definition.id == _selected else LinhAnUISkin.MODE, 8, 5.0)
		var empty := StyleBoxEmpty.new()
		for style_type: String in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
			button.add_theme_stylebox_override(style_type, empty)
		# Native Button icon expansion shares one width budget with the label.
		# Fixed icon + separate text guarantees the long Thời Không Ấn label
		# never reduces its icon to a dot.
		var stack := VBoxContainer.new()
		stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stack.alignment = BoxContainer.ALIGNMENT_CENTER
		stack.add_theme_constant_override("separation", 0)
		button.add_child(stack)
		stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var icon := TextureRect.new()
		icon.name = "SigilIcon"
		icon.texture = load("res://assets/v3/linh_an/sigils/" + definition.id + ".png") as Texture2D
		icon.custom_minimum_size = Vector2(22, 22)
		icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stack.add_child(icon)
		var title := LinhAnQaSkin.label(definition.name_vi, 10)
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stack.add_child(title)
		button.toggle_mode = true
		button.button_group = group
		grid.add_child(button)
		button.set_pressed_no_signal(definition.id == _selected)
		button.pressed.connect(func() -> void: _select_sigil(definition.id, grid))
	_progress = LinhAnQaSkin.label("", 12, MUTED)
	_progress.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	self.add_child(_progress)

	var form := HBoxContainer.new()
	form.add_theme_constant_override("separation", 8)
	form.mouse_filter = Control.MOUSE_FILTER_PASS
	self.add_child(form)
	_level = _numeric_field(form, "Cấp")
	_ascension = _numeric_field(form, "Thăng Hoa")
	_progress_apply = LinhAnQaSkin.button("Áp dụng", &"RuneDetailAction", 12)
	self.add_child(_progress_apply)
	_progress_apply.pressed.connect(_set_progress)
	_level.text_changed.connect(func(_value: String) -> void: _update_progress_button())
	_ascension.text_changed.connect(func(_value: String) -> void: _update_progress_button())

	LinhAnQaSkin.rule(self)
	self.add_child(LinhAnQaSkin.label("Tua online", 13, GOLD))
	_time_row(false)
	self.add_child(LinhAnQaSkin.label("Giả lập ngoại tuyến", 13, GOLD))
	_time_row(true)
	self.add_child(LinhAnQaSkin.wrap("Ngoại tuyến tính đúng giới hạn 8 giờ và lưu trước khi hiện thưởng."))
	refresh()


func _select_sigil(id: String, grid: GridContainer) -> void:
	if not _guard.call():
		_sync_sigil_tiles(grid)
		return
	_selected = id
	_sync_sigil_tiles(grid)
	_level.clear()
	_ascension.clear()
	refresh()


func _sync_sigil_tiles(grid: GridContainer) -> void:
	for i in grid.get_child_count():
		var button := grid.get_child(i) as Button
		var selected := _config.sigils[i].id == _selected
		button.set_pressed_no_signal(selected)
		var frame := button.get_node("SigilTileFrame") as Panel
		LinhAnUISkin.panel_art(frame, LinhAnUISkin.GLOW if selected else LinhAnUISkin.MODE, 8, 5.0)


func _numeric_field(parent: Container, caption: String) -> LineEdit:
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.mouse_filter = Control.MOUSE_FILTER_PASS
	parent.add_child(column)
	column.add_child(LinhAnQaSkin.label(caption, 11))
	var input := LineEdit.new()
	input.custom_minimum_size.y = 44
	input.add_theme_font_size_override("font_size", 14)
	input.placeholder_text = ""
	input.accessibility_name = "Nhập " + caption
	column.add_child(input)
	return input


func _update_progress_button() -> void:
	if _progress_apply != null:
		_progress_apply.disabled = _level.text.is_empty() or _ascension.text.is_empty()


func _small_integer(text: String) -> bool:
	if text.is_empty() or text.length() > 3:
		return false
	for i in text.length():
		if text.unicode_at(i) < 48 or text.unicode_at(i) > 57:
			return false
	return true


func _set_progress() -> void:
	if not _guard.call():
		return
	if not _small_integer(_level.text) or not _small_integer(_ascension.text):
		status_requested.emit("Nhập số nguyên hợp lệ.", RED)
		return
	var ok := _session.set_progress(_selected, _level.text.to_int(), _ascension.text.to_int())
	if ok:
		_level.clear()
		_ascension.clear()
	result.emit(ok)


func _time_row(offline: bool) -> void:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_theme_constant_override("separation", 4)
	self.add_child(row)
	for i in TIMES.size():
		var button := LinhAnQaSkin.button(TIME_NAMES[i], &"RuneDetailAction", 11)
		row.add_child(button)
		button.pressed.connect(_advance_time.bind(TIMES[i], offline))


func _advance_time(duration: int, offline: bool) -> void:
	if not _guard.call():
		return
	var ok := _session.simulate_offline_ms(duration) if offline else _session.advance_online_ms(duration)
	result.emit(ok)
	if offline and ok:
		offline_simulated.emit()


func refresh() -> void:
	var snapshot := _session.snapshot()
	if snapshot == null:
		return
	for id in _wallet_rows:
		if id == "":
			_wallet_rows[id].refresh(snapshot.essence, true)
		else:
			var row := snapshot.sigils[id]
			_wallet_rows[id].refresh(row.stones, row.level > 0)
	if _progress != null:
		var row := snapshot.sigils[_selected]
		var name_vi := _config.find_sigil(_selected).name_vi
		_progress.text = "%s · Cấp %d/%d · TH %d" % [name_vi, row.level, row.cap(), row.ascensions] \
			if row.level > 0 else name_vi + " · Chưa mở"
		_update_progress_button()


func _add_action(text: String, intent: Callable) -> void:
	var button := LinhAnQaSkin.button(text, &"RuneDetailAction", 13)
	button.pressed.connect(func() -> void:
		if _guard.call():
			result.emit(intent.call())
	)
	self.add_child(button)
