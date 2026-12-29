class_name FooterTab
extends Button

var artwork: Texture2D
var twin_seal := false
var _image: TextureRect
var _seal: SealOverlay


func _ready() -> void:
	_image = UiParts.icon(artwork, 0)
	add_child(_image)
	_center(_image, Vector2(54, 52) if twin_seal else Vector2(38, 38))
	_seal = SealOverlay.new()
	_seal.twin = twin_seal
	add_child(_seal)
	_center(_seal, Vector2(54, 44) if twin_seal else Vector2(45, 45))


func set_locked(locked: bool, reduced_motion: bool) -> void:
	disabled = locked
	_image.modulate = Color(0.83, 0.79, 0.9) if locked else Color.WHITE
	_seal.display(SealOverlay.State.SEALED if locked else SealOverlay.State.OPEN, reduced_motion)


func _center(node: Control, diameter: Vector2) -> void:
	node.set_anchors_and_offsets_preset(PRESET_CENTER)
	node.offset_left = -diameter.x * 0.5
	node.offset_top = -diameter.y * 0.5
	node.offset_right = diameter.x * 0.5
	node.offset_bottom = diameter.y * 0.5
