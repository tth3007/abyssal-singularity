class_name AwakeningRuneSlot
extends Button

const SIZE := 48

var _icon: TextureRect
var _caption: Label
var _seal: SealOverlay
var _frame: StyleBox
var _matched: StyleBox
var _selected: StyleBox


func _ready() -> void:
	theme_type_variation = &"CompactAction"
	custom_minimum_size = Vector2(SIZE, 63)
	size_flags_horizontal = SIZE_EXPAND_FILL
	_frame = get_theme_stylebox(&"normal")
	_matched = AwakeningDisplay.framed(AwakeningDisplay.MINT, _frame)
	_selected = AwakeningDisplay.framed(AwakeningDisplay.GOLD, _frame)
	var center := CenterContainer.new()
	center.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(center)
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var stack := UiParts.stack(center, 0)
	stack.mouse_filter = MOUSE_FILTER_IGNORE
	_icon = UiParts.icon(null, 37)
	_icon.size_flags_horizontal = SIZE_SHRINK_CENTER
	stack.add_child(_icon)
	_seal = SealOverlay.new()
	_icon.add_child(_seal)
	_seal.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_caption = UiParts.label("", 11)
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(_caption)


func display(entry: Dictionary, caption: String, opened: bool, selected: bool, match_status: int,
		enabled: bool, reduced_motion: bool) -> void:
	_icon.texture = entry.icon
	_caption.text = caption
	_seal.display(SealOverlay.State.OPEN if opened else SealOverlay.State.SEALED, reduced_motion)
	_icon.self_modulate.a = 1.0 if opened else 0.76
	add_theme_stylebox_override(&"normal", _selected if selected else (_matched if match_status == 1 else _frame))
	disabled = not enabled
	accessibility_name = " · ".join([UiParts.rune_name(entry), caption])
	if match_status >= 0:
		accessibility_name += " · " + tr("awakening.matched" if match_status == 1 else "awakening.unmatched")
	tooltip_text = accessibility_name
