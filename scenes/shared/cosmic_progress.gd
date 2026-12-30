class_name CosmicProgress
extends ProgressBar

var tint := Color("#b571fc")
var percent_label := false
var _caption: Label


func _ready() -> void:
	theme_type_variation = &"RuneCycleTrack"
	show_percentage = false
	step = 0.0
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
	if _caption != null:
		_caption.text = "%d%%" % (100 if ratio >= 1.0 else mini(99, floori(ratio * 100.0 + 0.00001)))
	queue_redraw()


func _draw() -> void:
	var left := 2.0
	var right := size.x - 2.0
	var middle := size.y * 0.5
	var extent := (right - left) * ratio
	if extent > 0.0 and size.y > 4.0:
		_draw_liquid(left, middle, extent)
	for x: float in [left, right]:
		var center := Vector2(x, middle)
		draw_colored_polygon(PackedVector2Array([
			center + Vector2(0, -4), center + Vector2(3, 0),
			center + Vector2(0, 4), center + Vector2(-3, 0),
		]), Color("#d6b9ee"))


func _draw_liquid(left: float, middle: float, extent: float) -> void:
	var half_height := middle - 2.0
	var radius := minf(half_height, extent * 0.5)
	var curve_x := left + extent - radius
	var upper := tint.lightened(0.22)
	var lower := tint.darkened(0.52)
	var polygon := PackedVector2Array([Vector2(left, 2.0)])
	var colors := PackedColorArray([upper])
	# Sample the right-hand meniscus and shade only across the height.
	for index: int in 13:
		var angle := lerpf(-PI * 0.5, PI * 0.5, float(index) / 12.0)
		var point := Vector2.from_angle(angle)
		polygon.append(Vector2(curve_x + point.x * radius, middle + point.y * half_height))
		colors.append(upper.lerp(lower, (point.y + 1.0) * 0.5))
	polygon.append(Vector2(left, size.y - 2.0))
	colors.append(lower)
	draw_polygon(polygon, colors)
