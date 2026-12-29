class_name RunePortrait
extends Control

const SEGMENTS := 48
const FRAME := preload("res://assets/ui/concept/medallion_rim.png")
# Bright artwork bounds measured in the original 256 px textures.
const SOURCE_CENTERS := {
	"blood": Vector2(-1, -10), "flame": Vector2(-2, -8),
	"frost": Vector2(-1, -4), "light": Vector2(-1, -11),
	"nature": Vector2(-1, -4), "storm": Vector2(-1, -4),
	"void": Vector2(-3, -12),
}

var rim := Color.TRANSPARENT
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
	var art: String = texture.resource_path.get_file().get_basename()
	var texture_offset: Vector2 = SOURCE_CENTERS.get(art, Vector2.ZERO) / 256.0
	var radius := minf(size.x, size.y) * 0.5 - (5.0 if rim.a > 0.0 else 0.0)
	var vertices := PackedVector2Array()
	var uvs := PackedVector2Array()
	for i: int in SEGMENTS:
		var unit := Vector2.from_angle(TAU * float(i) / SEGMENTS)
		vertices.append(size * 0.5 + unit * radius)
		uvs.append(Vector2(0.5, 0.5) + texture_offset + unit * 0.5)
	draw_polygon(vertices, PackedColorArray([Color.WHITE]), uvs, texture)
	if rim.a > 0.0:
		var extent := Vector2.ONE * (radius + 5.0) * 2.0
		draw_texture_rect(FRAME, Rect2((size - extent) * 0.5, extent), false, rim.lightened(0.55))
