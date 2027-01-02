class_name LinhAnSeal
extends Control

## Procedural metallic links, recreating the approved Phong Ấn overlay,
## without painting over or modifying the original assets.
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _draw() -> void:
	var side := minf(size.x, size.y)
	var center := size / 2.0
	var radius := side * 0.45
	for direction: int in [1, -1]:
		var angle := deg_to_rad(float(direction) * 45.0)
		var axis := Vector2.RIGHT.rotated(angle)
		var half := radius * 1.414
		for index in range(7):
			var t := (float(index) + 0.5) / 7.0
			var point := center + axis * lerpf(-half, half, t)
			draw_set_transform(point, angle)
			var w := side * 0.20
			var h := side * 0.11
			var loop := PackedVector2Array([
				Vector2(-w * 0.36, -h / 2), Vector2(w * 0.36, -h / 2),
				Vector2(w / 2, -h * 0.20), Vector2(w / 2, h * 0.20),
				Vector2(w * 0.36, h / 2), Vector2(-w * 0.36, h / 2),
				Vector2(-w / 2, h * 0.20), Vector2(-w / 2, -h * 0.20),
				Vector2(-w * 0.36, -h / 2)])
			draw_polyline(loop, Color("#50465a"), 2.2, true)
			draw_polyline(loop, Color("#d1c2dc"), 1.0, true)
	draw_set_transform(Vector2.ZERO)
	var r := side * 0.11
	var gem := PackedVector2Array([center + Vector2(0, -r), center + Vector2(r, 0),
		center + Vector2(0, r), center + Vector2(-r, 0)])
	draw_colored_polygon(gem, Color("#9268bc"))
	gem.append(gem[0])
	draw_polyline(gem, Color("#e3d1f8"), 1.0, true)
