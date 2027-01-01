class_name AwakeningRuneSlot
extends Button

const SIZE := 48
const PORTRAIT_SIZE := 46
const TILE_FILL := Color("#181322")
const TILE_BORDER := Color("#786b8a")

var _icon: TextureRect
var _caption: Label
var _seal: SealOverlay
var _neutral: StyleBoxFlat
var _matched: StyleBoxFlat
var _selected: StyleBoxFlat


func _ready() -> void:
	theme_type_variation = &"CompactAction"
	custom_minimum_size = Vector2(SIZE, 63)
	size_flags_horizontal = SIZE_EXPAND_FILL
	_neutral = _tile(TILE_BORDER, 1)
	_matched = _tile(AwakeningDisplay.MINT, 2)
	_selected = _tile(AwakeningDisplay.GOLD, 2)
	var focus := _tile(Color("#e6d9f5"), 1)
	focus.draw_center = false
	focus.set_expand_margin_all(2)
	add_theme_stylebox_override(&"focus", focus)
	var center := CenterContainer.new()
	center.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(center)
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var stack := UiParts.stack(center, 0)
	stack.mouse_filter = MOUSE_FILTER_IGNORE
	_icon = UiParts.icon(null, PORTRAIT_SIZE)
	_icon.size_flags_horizontal = SIZE_SHRINK_CENTER
	stack.add_child(_icon)
	_seal = SealOverlay.new()
	_icon.add_child(_seal)
	_seal.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_caption = UiParts.label("", 11)
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.clip_text = true
	_caption.resized.connect(func() -> void: UiParts.fit_text(_caption, _caption.text, 11))
	stack.add_child(_caption)
	resized.connect(func() -> void: stack.custom_minimum_size.x = maxf(PORTRAIT_SIZE, size.x - 2.0))


func display(entry: Dictionary, caption: String, opened: bool, selected: bool, match_status: int,
		enabled: bool, reduced_motion: bool) -> void:
	_icon.texture = entry.icon
	UiParts.fit_text(_caption, caption, 11)
	_seal.display(SealOverlay.State.OPEN if opened else SealOverlay.State.SEALED, reduced_motion)
	_icon.self_modulate.a = 1.0 if opened else 0.76
	var frame := _neutral
	if selected:
		frame = _selected
	elif opened and match_status == 1:
		frame = _matched
	for style: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"disabled"]:
		add_theme_stylebox_override(style, frame)
	_caption.modulate = Color.WHITE if enabled else Color("#ddd1e7")
	disabled = not enabled
	accessibility_name = " · ".join([UiParts.rune_name(entry), caption])
	if match_status >= 0:
		accessibility_name += " · " + tr("awakening.matched" if match_status == 1 else "awakening.unmatched")
	tooltip_text = accessibility_name


func _tile(outline: Color, width: int) -> StyleBoxFlat:
	var frame := StyleBoxFlat.new()
	frame.bg_color = TILE_FILL
	frame.border_color = outline
	frame.set_border_width_all(width)
	frame.set_corner_radius_all(5)
	return frame
