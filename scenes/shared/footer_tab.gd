class_name FooterTab
extends Button

var artwork: Texture2D
var wide_art := false
var show_separator := false
var rail_edge := 0
var _image: TextureRect
var _seal: SealOverlay


func _ready() -> void:
	_image = UiParts.icon(artwork, 0)
	if wide_art:
		var crop := AtlasTexture.new()
		crop.atlas = artwork
		crop.region = Rect2(0, 46, 256, 161)
		crop.filter_clip = true
		_image.texture = crop
	add_child(_image)
	_seal = SealOverlay.new()
	add_child(_seal)
	set_compact(false)


func set_selected(active: bool) -> void:
	set_pressed_no_signal(active)
	queue_redraw()


func set_compact(compact: bool) -> void:
	custom_minimum_size.y = 48.0 if compact else 61.0
	var icon_side := 46.0 if compact else 55.0
	_center(_image, Vector2(70, icon_side) if wide_art else Vector2.ONE * icon_side)
	_center(_seal, Vector2.ONE * (47.0 if compact else 55.0))


func set_locked(locked: bool, reduced_motion: bool) -> void:
	disabled = locked
	_image.modulate = Color(0.90, 0.87, 0.95) if locked else Color.WHITE
	_seal.display(SealOverlay.State.SEALED if locked else SealOverlay.State.OPEN, reduced_motion)


func _center(node: Control, diameter: Vector2) -> void:
	node.set_anchors_and_offsets_preset(PRESET_CENTER)
	node.offset_left = -diameter.x * 0.5
	node.offset_top = -diameter.y * 0.5
	node.offset_right = diameter.x * 0.5
	node.offset_bottom = diameter.y * 0.5


func _draw() -> void:
	if show_separator:
		draw_line(Vector2(0, 7), Vector2(0, size.y - 7), Color(0.77, 0.65, 0.85, 0.14), 1.0, true)
	if not button_pressed:
		return
	var frame := Rect2(Vector2(1.5, 2), size - Vector2(3, 4))
	# On either end, the rail supplies the outer edge and both outer corners.
	var line_color := Color(0.74, 0.42, 1.0, 0.15)
	var left := frame.position.x + (13.0 if rail_edge == -1 else 0.0)
	var right := frame.end.x - (13.0 if rail_edge == 1 else 0.0)
	for y: float in [frame.position.y, frame.end.y]:
		draw_line(Vector2(left, y), Vector2(right, y), line_color, 1.0, true)
	for x: float in [-1.0, 1.0]:
		if x == rail_edge:
			continue
		var side := frame.get_center().x + frame.size.x * x * 0.5
		draw_line(Vector2(side, frame.position.y), Vector2(side, frame.end.y), line_color, 1.0, true)
		for y: float in [-1.0, 1.0]:
			var center := frame.get_center() + frame.size * Vector2(x, y) * 0.5
			var dx := Vector2(-x, 0)
			var dy := Vector2(0, -y)
			var corner := PackedVector2Array([center + dx * 13, center + dx * 3,
				center + dy * 3, center + dy * 13])
			draw_polyline(corner, Color(0.68, 0.31, 1.0, 0.42), 5.0, true)
			draw_polyline(corner, Color("#e1b5ff"), 1.2, true)
			draw_polyline(PackedVector2Array([center + dx * 11, center + (dx + dy) * 4,
				center + dy * 11]), Color("#b673ed"), 0.9, true)
