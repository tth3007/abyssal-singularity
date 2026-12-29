class_name RunePortrait
extends Control

const SEGMENTS := 48

var texture: Texture2D:
	set(value):
		if texture != value:
			texture = value
			queue_redraw()


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE


func _draw() -> void:
	if texture == null:
		return
	var radius := minf(size.x, size.y) * 0.5
	var vertices := PackedVector2Array()
	var uvs := PackedVector2Array()
	for i: int in SEGMENTS:
		var unit := Vector2.from_angle(TAU * float(i) / SEGMENTS)
		vertices.append(size * 0.5 + unit * radius)
		uvs.append(Vector2(0.5, 0.5) + unit * 0.5)
	draw_polygon(vertices, PackedColorArray([Color.WHITE]), uvs, texture)
