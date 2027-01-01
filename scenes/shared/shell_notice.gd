class_name ShellNotice
extends PanelContainer
## Non-blocking feedback. Normal failures expire; save failures stay until a verified retry.

var label: Label
var key := ""
var _timer: Timer
var _persistent := false
var _active := true
var _catching_up := false
var _header: Control
var _insets := Vector4.ZERO


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	offset_left = 8
	offset_right = -8
	offset_top = 6
	z_index = 30
	mouse_filter = MOUSE_FILTER_IGNORE
	theme_type_variation = &"CompactPanel"
	var inset := UiParts.compact_inset(self, Vector2(10, 6))
	inset.mouse_filter = MOUSE_FILTER_IGNORE
	var row := UiParts.row(inset, 4)
	row.mouse_filter = MOUSE_FILTER_IGNORE
	label = UiParts.label("", 13)
	label.clip_text = true
	label.size_flags_horizontal = SIZE_EXPAND_FILL
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.modulate = Color("#ffc1ce")
	label.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_child(label)
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.wait_time = 3.0
	_timer.timeout.connect(dismiss_transient)
	add_child(_timer)
	hide()


func bind_header(header: Control) -> void:
	_header = header
	_header.item_rect_changed.connect(_position_below_header)
	_header.visibility_changed.connect(_position_below_header)
	_position_below_header()


func set_insets(insets: Vector4) -> void:
	_insets = insets
	_position_below_header()


func _position_below_header() -> void:
	var shell := get_parent() as Control
	if shell == null:
		return
	var gap := maxf(8.0, (shell.size.x - _insets.x - _insets.z - 220.0) * 0.5)
	offset_left = _insets.x + gap
	offset_right = -_insets.z - gap
	var top := _insets.y + 6.0
	if is_instance_valid(_header) and _header.is_visible_in_tree():
		top = maxf(top, _header.get_global_rect().end.y - shell.get_global_rect().position.y + 4.0)
	# Measure against the intended width before changing size: a wrapping Label
	# measured while hidden at width zero can make the panel hundreds of px tall.
	var text_width := maxf(40.0, shell.size.x - offset_left + offset_right - 20.0)
	_fit_message(text_width)
	var text_height := label.get_theme_font(&"font").get_height(13) * label.text.split("\n").size()
	offset_top = top
	offset_bottom = top + maxf(28.0, text_height + 14.0)


func _fit_message(width: float) -> void:
	var full := tr(key if not key.is_empty() else "status.unavailable")
	label.tooltip_text = full
	label.accessibility_name = full
	var font := label.get_theme_font(&"font")
	var lines: PackedStringArray = []
	var line := ""
	for word: String in full.split(" ", false):
		var next := word if line.is_empty() else line + " " + word
		if not line.is_empty() and font.get_string_size(next, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x > width:
			lines.append(line)
			line = word
		else:
			line = next
	if not line.is_empty():
		lines.append(line)
	label.text = "\n".join(lines)


func show_key(message: String, keep := false) -> void:
	if _persistent and message != "status.save_failed":
		return
	key = message
	_persistent = keep or key == "status.save_failed"
	if _persistent:
		_timer.stop()
	else:
		_timer.start()
	_sync()


func dismiss_transient() -> void:
	if _persistent:
		return
	key = ""
	_timer.stop()
	_sync()


func saved() -> void:
	if key == "status.save_failed":
		_persistent = false
		key = ""
		_sync()


func refresh(active: bool, catching_up: bool) -> void:
	_active = active
	_catching_up = catching_up
	_sync()


func _sync() -> void:
	var shown := not _catching_up and (not key.is_empty() or not _active)
	label.visible = shown
	visible = shown
	if shown:
		_position_below_header()
