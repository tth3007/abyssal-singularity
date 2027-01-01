class_name ShellNotice
extends PanelContainer
## Non-blocking feedback. Normal failures expire; save failures stay until a verified retry.

var label: Label
var key := ""
var _timer: Timer
var _persistent := false
var _active := true
var _catching_up := false


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	offset_left = 8
	offset_right = -8
	offset_top = 6
	z_index = 30
	mouse_filter = MOUSE_FILTER_IGNORE
	theme_type_variation = &"CompactPanel"
	var row := UiParts.row(UiParts.compact_inset(self, Vector2(10, 6)), 4)
	row.mouse_filter = MOUSE_FILTER_IGNORE
	label = UiParts.wrapped("", 13)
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


func set_insets(insets: Vector4) -> void:
	offset_left = insets.x + 8
	offset_right = -insets.z - 8
	offset_top = insets.y + 6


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
	label.text = tr(key if not key.is_empty() else "status.unavailable")
	label.visible = shown
	visible = shown
