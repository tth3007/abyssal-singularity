class_name LinhAnStamp
extends Control

## Small vector states, no new image asset; the touch hitbox belongs to parent.
enum Kind { LOCKED, CURRENT, DONE, LIST, READY }
var kind: Kind = Kind.LOCKED

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func set_kind(value: Kind) -> void:
	kind = value
	queue_redraw()

func _draw() -> void:
	var center := size / 2.0
	var side := minf(size.x, size.y)
	match kind:
		Kind.DONE:
			draw_circle(center, side * 0.47, Color("#223b28"), true, -1, true)
			draw_arc(center, side * 0.47, 0, TAU, 28, Color("#6fba73"), 0.8, true)
			draw_polyline(PackedVector2Array([center + Vector2(-0.25, 0) * side,
				center + Vector2(-0.06, 0.20) * side, center + Vector2(0.28, -0.24) * side]),
				Color("#8be58c"), 1.6, true)
		Kind.LIST:
			for i in range(3):
				var p := Vector2(size.x * 0.22, size.y * (0.23 + 0.27 * i))
				var r := side * 0.06
				draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r), p + Vector2(r, 0),
					p + Vector2(0, r), p + Vector2(-r, 0)]), Color("#cba8ef"))
				draw_line(p + Vector2(side * 0.19, 0), Vector2(size.x * 0.86, p.y), Color("#dfd0ef"), 1.1, true)
		Kind.READY:
			draw_circle(center, side * 0.43, Color("#f5ce78"), true, -1, true)
			draw_arc(center, side * 0.43, 0, TAU, 20, Color("#fff0b5"), 0.6, true)
		_:
			var active := kind == Kind.CURRENT
			LinhAnSeal.paint_lock(self, center, side * 0.96, Color("#ffdf91") if active else Color("#89789b"),
				Color("#704c27") if active else Color("#271d35"))
