class_name CosmicProgress
extends ProgressBar

var tint := Color("#b571fc")
var reduced_motion := false
var percent_label := false
var _caption: Label
var _fill: StyleBoxFlat


func _ready() -> void:
	theme_type_variation = &"RuneCycleTrack"
	show_percentage = false
	_fill = get_theme_stylebox(&"fill").duplicate() as StyleBoxFlat
	add_theme_stylebox_override(&"fill", _fill)
	if percent_label:
		_caption = UiParts.label("", 13)
		_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_caption.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(_caption)
		_caption.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_update_visual()


func display_fraction(fraction: float, monotonic := false) -> void:
	var target := clampf(fraction, 0.0, 1.0) * max_value
	value = maxf(value, target) if monotonic else target
	_update_visual()


func _update_visual() -> void:
	_fill.bg_color = tint.darkened(0.45)
	if _caption != null:
		_caption.text = "%d%%" % floori(ratio * 100.0 + 0.00001)
	queue_redraw()


func _draw() -> void:
	var end := lerpf(2.0, size.x - 2.0, ratio)
	if end < 4 or size.y < 5:
		return
	var middle := size.y * 0.5
	var bright := tint.lightened(0.75)
	var time_offset := 0.0 if reduced_motion else fposmod(Time.get_ticks_msec() * 0.00018, 1.0)
	for index: int in 24:
		var along := fposmod(index * 0.618 + time_offset, 1.0)
		var y := middle + (fposmod(index * 0.37, 1.0) - 0.5) * (size.y - 5.0)
		draw_circle(Vector2(lerpf(2.0, end - 1.0, along), y), 0.55, Color(bright, 0.78), true, -1, true)
	draw_line(Vector2(maxf(2.0, end - 7.0), middle), Vector2(end, middle),
		Color(bright, 0.65), 2.0, true)
	draw_line(Vector2(end, 2.0), Vector2(end, size.y - 2.0), bright, 1.0, true)
