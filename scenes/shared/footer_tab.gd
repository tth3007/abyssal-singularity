class_name FooterTab
extends Button

var artwork: Texture2D
var show_separator := false
var rail_edge := 0
var _image: TextureRect
var _seal: SealOverlay
var _rail_style: StyleBoxTexture
var _ready_dot: ReadinessDot


func _ready() -> void:
	_image = UiParts.icon(artwork, 0)
	_rail_style = (get_parent() as Control).get_theme_stylebox(&"panel", &"NavigationRail") as StyleBoxTexture
	resized.connect(queue_redraw)
	add_child(_image)
	_seal = SealOverlay.new()
	add_child(_seal)
	_ready_dot = ReadinessDot.new()
	add_child(_ready_dot)
	set_compact(false)


func set_selected(active: bool) -> void:
	set_pressed_no_signal(active)
	queue_redraw()


func set_compact(compact: bool) -> void:
	custom_minimum_size.y = 44.0 if compact else 52.0
	var icon_side := 40.0 if compact else 46.0
	_center(_image, Vector2.ONE * icon_side)
	_center(_seal, Vector2.ONE * (40.0 if compact else 46.0))


func set_locked(locked: bool, reduced_motion: bool) -> void:
	disabled = locked
	_image.modulate = Color(0.90, 0.87, 0.95) if locked else Color.WHITE
	_seal.display(SealOverlay.State.SEALED if locked else SealOverlay.State.OPEN, reduced_motion)


func set_readiness(ready: bool) -> void:
	_ready_dot.visible = ready and not disabled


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
	for side: int in [SIDE_LEFT, SIDE_RIGHT]:
		var top := selected_corner_rect(side, SIDE_TOP)
		var bottom := selected_corner_rect(side, SIDE_BOTTOM)
		if not _is_rail_edge(side):
			var x := top.position.x + 0.5 if side == SIDE_LEFT else top.end.x - 0.5
			draw_line(Vector2(x, top.end.y), Vector2(x, bottom.position.y), Color(0.74, 0.42, 1, 0.22), 1.0, true)
		_draw_corner(side, SIDE_TOP, top)
		_draw_corner(side, SIDE_BOTTOM, bottom)


func selected_corner_rect(side: Side, vertical: Side) -> Rect2:
	var corner_size := Vector2(_rail_style.get_texture_margin(side), _rail_style.get_texture_margin(vertical))
	var inset := 0.0 if _is_rail_edge(side) else 1.5
	var x := inset if side == SIDE_LEFT else size.x - inset - corner_size.x
	var y := 0.0 if vertical == SIDE_TOP else size.y - corner_size.y
	return Rect2(Vector2(x, y), corner_size)


func _is_rail_edge(side: Side) -> bool:
	return rail_edge == (-1 if side == SIDE_LEFT else 1)


func _draw_corner(side: Side, vertical: Side, target: Rect2) -> void:
	# The source and destination use the rail's unscaled nine-slice margins.
	var region := _rail_style.region_rect
	if not region.has_area():
		region = Rect2(Vector2.ZERO, _rail_style.texture.get_size())
	var x := region.position.x if side == SIDE_LEFT else region.end.x - target.size.x
	var y := region.position.y if vertical == SIDE_TOP else region.end.y - target.size.y
	var corner := Rect2(Vector2(x, y), target.size)
	draw_texture_rect_region(_rail_style.texture, target, corner, Color(1.17, 1.08, 1.28))
