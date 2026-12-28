class_name RuneOrbit
extends Control

var entries: Array[Dictionary] = []
var _states: Dictionary = {}


func _ready() -> void:
	custom_minimum_size.y = 172
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func refresh(states: Dictionary) -> void:
	_states = states
	queue_redraw()


func _draw() -> void:
	if entries.is_empty():
		return
	var center := size * 0.5
	var radius := minf(65, size.x * 0.32)
	draw_circle(center, radius + 16, Color("#100e1b"), true, -1, true)
	for ring: float in [radius + 15, radius, 39.0, 27.0]:
		draw_arc(center, ring, 0.0, TAU, 96, Color("#635070"), 1.0, true)
	for index: int in entries.size():
		var entry: Dictionary = entries[index]
		var angle := TAU * float(index) / entries.size() - PI / 2.0
		var point := center + Vector2.from_angle(angle) * radius
		var state: Dictionary = _states.get(entry.id, {})
		var active: bool = state.get("unlocked", false)
		var tint: Color = entry.color if active else Color("#514359")
		draw_line(center + Vector2.from_angle(angle) * 40.0, point, Color("#392c49"), 1.0, true)
		draw_circle(point, 14.0, Color("#0c0a13"), true, -1, true)
		if entry.icon != null:
			draw_texture_rect(entry.icon, Rect2(point - Vector2(13, 13), Vector2(26, 26)), false,
				Color.WHITE if active else Color(0.43, 0.43, 0.43, 1.0))
		draw_arc(point, 14.0, 0.0, TAU, 32, tint, 1.0, true)
		if active and state.phase > 0.0:
			draw_arc(point, 16.0, -PI / 2.0, -PI / 2.0 + TAU * state.phase, 32, tint, 2.0, true)
	var core := PackedVector2Array([center + Vector2(0, -15), center + Vector2(9, 0),
		center + Vector2(0, 15), center + Vector2(-9, 0)])
	draw_colored_polygon(core, Color("#b68ae8"))
	draw_line(center + Vector2(0, -15), center + Vector2(0, 15), Color("#f1eaf8"), 1.0, true)
