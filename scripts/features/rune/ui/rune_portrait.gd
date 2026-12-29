class_name RunePortrait
extends Control

const FRAME := preload("res://assets/ui/concept/medallion_rim.png")

var rim := Color.TRANSPARENT
var texture: Texture2D:
	set(value):
		if texture != value:
			texture = value
			queue_redraw()


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


func _draw() -> void:
	if texture == null:
		return
	var side := minf(size.x, size.y) - (10.0 if rim.a > 0.0 else 0.0)
	var extent := Vector2.ONE * side
	draw_texture_rect(texture, Rect2((size - extent) * 0.5, extent), false)
	if rim.a > 0.0:
		var frame_size := extent + Vector2.ONE * 10.0
		draw_texture_rect(FRAME, Rect2((size - frame_size) * 0.5, frame_size), false, rim.lightened(0.55))
