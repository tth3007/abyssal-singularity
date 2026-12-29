class_name RuneCycleBar
extends HBoxContainer

var bar: ProgressBar
var remaining: Label
var _fill: StyleBoxFlat


func _ready() -> void:
	add_theme_constant_override(&"separation", 8)
	bar = ProgressBar.new()
	bar.theme_type_variation = &"RuneCycleTrack"
	bar.show_percentage = false
	bar.max_value = 1.0
	bar.custom_minimum_size.y = 12
	bar.size_flags_horizontal = SIZE_EXPAND_FILL
	bar.size_flags_vertical = SIZE_SHRINK_CENTER
	_fill = bar.get_theme_stylebox(&"fill").duplicate() as StyleBoxFlat
	bar.add_theme_stylebox_override(&"fill", _fill)
	add_child(bar)
	bar.draw.connect(_draw_end_caps)
	remaining = UiParts.label("", 13)
	remaining.custom_minimum_size.x = 48
	remaining.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(remaining)


func refresh(phase: float, seconds: float, tint: Color) -> void:
	bar.value = phase
	_fill.bg_color = tint.lightened(0.2)
	var full := tr("status.not_producing")
	remaining.text = full
	if seconds >= 0.0:
		var value := UiParts.localized_decimal("%.1f" % (ceilf(seconds * 10.0) / 10.0))
		remaining.text = tr("rune.cycle_short") % value
		full = tr("rune.cycle_seconds") % value
	bar.accessibility_name = tr("stat.cycle")
	bar.accessibility_description = full
	remaining.accessibility_name = full


func _draw_end_caps() -> void:
	var y := bar.size.y * 0.5
	for x: float in [2.0, bar.size.x - 2.0]:
		var center := Vector2(x, y)
		bar.draw_colored_polygon(PackedVector2Array([
			center + Vector2(0, -4), center + Vector2(3, 0),
			center + Vector2(0, 4), center + Vector2(-3, 0),
		]), Color("#d6b9ee"))
