class_name ShieldLockBadge
extends Control


func _draw() -> void:
	draw_badge(self, size * 0.5)


static func draw_badge(canvas: CanvasItem, center: Vector2) -> void:
	var shield := PackedVector2Array([
		center + Vector2(-7, -4), center + Vector2(0, -8), center + Vector2(7, -4),
		center + Vector2(6, 4), center + Vector2(0, 8), center + Vector2(-6, 4),
	])
	var silver := Color("#d0bde8")
	canvas.draw_colored_polygon(shield, Color("#2e233e"))
	shield.append(shield[0])
	canvas.draw_polyline(shield, silver, 1.0, true)
	canvas.draw_arc(center - Vector2(0, 1), 2.1, PI, TAU, 8, silver, 1.1, true)
	canvas.draw_rect(Rect2(center + Vector2(-3, -1), Vector2(6, 5)), silver)
	canvas.draw_circle(center + Vector2(0, 1), 0.8, Color("#2e233e"), true, -1, true)
