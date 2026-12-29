class_name FooterTab
extends Button

var artwork: Texture2D
var twin_seal := false
var _image: TextureRect
var _seal: SealOverlay


func _ready() -> void:
	_image = UiParts.icon(artwork, 0)
	if twin_seal:
		var crop := AtlasTexture.new()
		crop.atlas = artwork
		crop.region = Rect2(0, 46, 256, 161)
		crop.filter_clip = true
		_image.texture = crop
	else:
		var cutout := ShaderMaterial.new()
		cutout.shader = preload("res://assets/ui/frames/crystal_cutout.gdshader")
		cutout.set_shader_parameter("use_chroma", false)
		_image.material = cutout
	add_child(_image)
	_center(_image, Vector2(64, 45) if twin_seal else Vector2(46, 46))
	_seal = SealOverlay.new()
	_seal.twin = twin_seal
	add_child(_seal)
	_center(_seal, Vector2(62, 46) if twin_seal else Vector2(47, 47))
	UiParts.trim_gem(self)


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
