class_name LinhAnSeal
extends Control

## The approved A seal: reveal artwork behind a thin violet ring and corner lock.
const RIM := Color("#8b72a5")
const LOCK_INK := Color("#d2bfec")
const LOCK_FILL := Color("#1e152d")

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


static func paint_lock(canvas: CanvasItem, center: Vector2, side: float, ink: Color, fill: Color) -> void:
	var shackle := side * 0.25
	var width := maxf(0.9, side * 0.105)
	var top := center - Vector2(0, side * 0.19)
	canvas.draw_arc(top, shackle, PI, TAU, 16, ink, width, true)
	for x: float in [-shackle, shackle]:
		canvas.draw_line(top + Vector2(x, 0), center + Vector2(x, 0), ink, width, true)
	var rect := Rect2(center - Vector2(side * 0.34, 0), Vector2(side * 0.68, side * 0.43))
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.set_border_width_all(1)
	style.border_color = ink
	style.set_corner_radius_all(2)
	canvas.draw_style_box(style, rect)
	canvas.draw_circle(center + Vector2(0, side * 0.14), side * 0.065, ink, true, -1, true)
	canvas.draw_line(center + Vector2(0, side * 0.16), center + Vector2(0, side * 0.27), ink, width, true)


func _draw() -> void:
	var side := minf(size.x, size.y)
	var center := size / 2.0
	var radius := side * 0.46
	draw_arc(center, radius, 0, TAU, 48, RIM, 1.0, true)
	for i in range(4):
		var point := center + Vector2.RIGHT.rotated(i * PI / 2.0) * radius
		var r := side * 0.033
		draw_colored_polygon(PackedVector2Array([point + Vector2(0, -r), point + Vector2(r, 0),
			point + Vector2(0, r), point + Vector2(-r, 0)]), RIM)
	var badge := center + Vector2.ONE * side * 0.27
	draw_circle(badge, side * 0.17, LOCK_FILL, true, -1, true)
	draw_arc(badge, side * 0.17, 0, TAU, 24, LOCK_INK, 1.0, true)
	paint_lock(self, badge, side * 0.24, LOCK_INK, LOCK_FILL)
