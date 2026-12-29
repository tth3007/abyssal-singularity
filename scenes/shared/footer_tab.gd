class_name FooterTab
extends Button

var artwork: Texture2D
var twin_seal := false
var _glow: TextureRect
var _image: TextureRect
var _seal: SealOverlay


func _ready() -> void:
	var colors := Gradient.new()
	colors.colors = PackedColorArray([Color("#c25dff"), Color(0.33, 0.02, 0.71, 0.0)])
	var flare := GradientTexture2D.new()
	flare.gradient = colors
	flare.fill = GradientTexture2D.FILL_RADIAL
	flare.fill_from = Vector2(0.5, 0.92)
	flare.fill_to = Vector2(0.5, 0.30)
	_glow = UiParts.icon(flare, 0)
	add_child(_glow)
	_glow.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_glow.modulate.a = 0.77
	_glow.stretch_mode = TextureRect.STRETCH_SCALE
	_glow.hide()
	_image = UiParts.icon(artwork, 0)
	if twin_seal:
		var crop := AtlasTexture.new()
		crop.atlas = artwork
		crop.region = Rect2(0, 46, 256, 161)
		crop.filter_clip = true
		_image.texture = crop
	add_child(_image)
	_seal = SealOverlay.new()
	_seal.twin = twin_seal
	add_child(_seal)
	set_compact(false)


func set_selected(active: bool) -> void:
	set_pressed_no_signal(active)
	_glow.visible = active


func set_compact(compact: bool) -> void:
	custom_minimum_size.y = 48.0 if compact else 61.0
	var icon_side := 46.0 if compact else 55.0
	_center(_image, Vector2(70, icon_side) if twin_seal else Vector2.ONE * icon_side)
	_center(_seal, Vector2(65, 46) if twin_seal else Vector2.ONE * (47.0 if compact else 55.0))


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
