class_name FooterTab
extends Button

var artwork: Texture2D
var wide_art := false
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
	if not button_pressed:
		return
	var center := Vector2(size.x * 0.5, size.y - 3)
	var width := minf(23, size.x * 0.32)
	var from := center - Vector2(width, 0)
	var to := center + Vector2(width, 0)
	draw_line(from, to, Color(0.64, 0.23, 1.0, 0.35), 5.0, true)
	draw_line(from, to, Color("#cd87ff"), 1.5, true)
