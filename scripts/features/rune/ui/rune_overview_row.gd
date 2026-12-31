class_name RuneOverviewRow
extends HBoxContainer
## Stable column proportions shared by the header and the scrolling Rune list.

signal detail_requested
signal action_requested(id: String, kind: String)

const RATIOS := [1.45, 0.92, 0.58, 1.02, 1.20]
const ESSENCE := preload("res://assets/ui/concept/essence.png")
const HEADER_ICONS := [preload("res://assets/ui/concept/compass.png"),
	preload("res://assets/ui/icons/rune_detail_level.png"),
	preload("res://assets/ui/icons/rune_detail_ascension.png"), ESSENCE,
	preload("res://assets/ui/icons/rune_detail_level.png")]
const HEADER_KEYS := ["orbit.title", "stat.level", "layer.ascension", "currency.essence", "action.upgrade"]
const ROW_HEIGHT := 48.0

var entry: Dictionary
var detail: Button
var action: Button
var _kind := ""
var _name: Label
var _labels: Array[Label] = []
var _seal: SealOverlay
var _portrait: TextureRect
var _amber: StyleBoxTexture


func build_heading() -> void:
	add_theme_constant_override(&"separation", 3)
	custom_minimum_size.y = 25
	for i: int in RATIOS.size():
		var cell := _cell(i)
		var icon := UiParts.icon(HEADER_ICONS[i], 17)
		cell.add_child(icon)
		icon.set_anchors_and_offsets_preset(PRESET_CENTER)
		icon.offset_left = -8.5
		icon.offset_right = 8.5
		icon.offset_top = -8.5
		icon.offset_bottom = 8.5
		cell.tooltip_text = tr(HEADER_KEYS[i])
		cell.accessibility_name = cell.tooltip_text


func build(rune: Dictionary) -> void:
	entry = rune
	custom_minimum_size.y = ROW_HEIGHT
	add_theme_constant_override(&"separation", 3)
	var name_cell := _cell(0)
	detail = Button.new()
	detail.flat = true
	detail.mouse_filter = MOUSE_FILTER_PASS
	name_cell.add_child(detail)
	detail.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	detail.pressed.connect(detail_requested.emit)
	_portrait = UiParts.icon(rune.icon, 0)
	detail.add_child(_portrait)
	_portrait.set_anchors_and_offsets_preset(PRESET_CENTER_LEFT)
	_portrait.offset_top = -14
	_portrait.offset_bottom = 14
	_portrait.offset_right = 28
	_seal = SealOverlay.new()
	_seal.medallion = true
	_portrait.add_child(_seal)
	_seal.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_name = UiParts.label("", 11)
	_name.clip_text = true
	_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_name.mouse_filter = MOUSE_FILTER_IGNORE
	detail.add_child(_name)
	_name.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_name.offset_left = 30
	_name.resized.connect(func() -> void: UiParts.fit_text(_name, _name.text, 11))
	for i: int in range(1, 4):
		var cell := _cell(i)
		var value := UiParts.label("—", 11)
		value.clip_text = true
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		value.mouse_filter = MOUSE_FILTER_IGNORE
		cell.add_child(value)
		value.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		value.resized.connect(func() -> void: UiParts.fit_text(value, value.text, 11))
		_labels.append(value)
	var action_cell := _cell(4)
	action = UiParts.button("")
	action.custom_minimum_size = Vector2(44, 44)
	action.theme_type_variation = &"ShopPrice"
	action.clip_text = true
	action.expand_icon = true
	action.add_theme_constant_override(&"icon_max_width", 12)
	action_cell.add_child(action)
	action.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	action.offset_top = 2
	action.offset_bottom = -2
	action.resized.connect(_fit_action)
	action.pressed.connect(func() -> void: action_requested.emit(entry.id, _kind))
	_amber = (action.get_theme_stylebox(&"disabled", &"ShopPrice") as StyleBoxTexture).duplicate()
	_amber.modulate_color = Color("#ffe0a1")


func _cell(index: int) -> Control:
	var cell := Control.new()
	cell.mouse_filter = MOUSE_FILTER_PASS
	cell.size_flags_horizontal = SIZE_EXPAND_FILL
	cell.size_flags_stretch_ratio = RATIOS[index]
	add_child(cell)
	return cell


func refresh(view: Dictionary) -> void:
	var state: Dictionary = view.runes[entry.id]
	var quote: Dictionary = view.rune_actions[entry.id]
	UiParts.fit_text(_name, UiParts.rune_name(entry).trim_suffix(" Ấn").trim_suffix(" Rune"), 11)
	detail.accessibility_name = UiParts.rune_name(entry)
	_seal.display(SealOverlay.State.OPEN if state.unlocked else SealOverlay.State.SEALED, view.reduced_motion)
	_portrait.modulate = Color.WHITE if state.unlocked else Color("#a79ab7")
	UiParts.fit_text(_labels[0], "%d/%d" % [state.level, quote.cap] if state.unlocked else "—", 11)
	UiParts.fit_text(_labels[1], str(state.ascension) if state.unlocked else "—", 11)
	var rate: Dictionary = view.get("rune_income", {}).get(entry.id, {})
	UiParts.fit_text(_labels[2], UiParts.wallet_number(rate) if state.unlocked and not rate.is_empty() else "—", 11)
	_kind = "ascend" if quote.maxed else ("buy" if state.unlocked else "unlock")
	var ascension := _kind == "ascend"
	action.disabled = not view.active or (not quote.ascend_allowed if ascension else not quote.allowed)
	action.icon = null if ascension else ESSENCE
	action.text = tr("action.ascend") if ascension else UiParts.wallet_number(quote.cost)
	action.tooltip_text = tr("action.ascend") if ascension else (tr("rune.buy_format") % [quote.count, action.text] if state.unlocked else tr("rune.unlock_format") % action.text)
	action.accessibility_name = UiParts.rune_name(entry) + " · " + action.tooltip_text
	for style: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed"]:
		if ascension:
			action.add_theme_stylebox_override(style, _amber)
		elif action.has_theme_stylebox_override(style):
			action.remove_theme_stylebox_override(style)
	_fit_action()


func _fit_action() -> void:
	var font := action.get_theme_font(&"font")
	var budget := action.size.x - 10 - (15 if action.icon != null else 0)
	var width := font.get_string_size(action.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	var fitted := 11 if width <= 0.0 or budget <= 0.0 else clampi(int(11 * budget / width), 9, 11)
	action.add_theme_font_size_override(&"font_size", fitted)
