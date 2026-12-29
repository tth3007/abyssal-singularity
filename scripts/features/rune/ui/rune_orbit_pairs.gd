class_name RuneOrbitPairs
extends VBoxContainer

signal effect_requested(anchor: Button, title: String, effect: String, color: Color)

const ICON := preload("res://assets/ui/icons/resonance.png")

var _definitions: Array[Dictionary] = []
var _chips: Array[Button] = []
var _shown: Array[Dictionary] = []


func configure(definitions: Array, entries: Array[Dictionary], capacity: int) -> void:
	add_theme_constant_override(&"separation", 0)
	var by_id := {}
	for index: int in entries.size():
		by_id[entries[index].id] = index
	for pair: Dictionary in definitions:
		var first: int = by_id[pair.rune_ids[0]]
		var second: int = by_id[pair.rune_ids[1]]
		_definitions.append(pair.merged({"first": first, "second": second,
			"first_rune": entries[first], "second_rune": entries[second]}))
	for index: int in capacity:
		var chip := UiParts.button("")
		chip.theme_type_variation = &"RuneDetailAction"
		chip.custom_minimum_size = Vector2(56, 30)
		chip.size_flags_horizontal = SIZE_SHRINK_BEGIN
		chip.icon = ICON
		chip.add_theme_constant_override(&"icon_max_width", 16)
		chip.add_theme_font_size_override(&"font_size", 11)
		add_child(chip)
		chip.hide()
		chip.pressed.connect(_show_effect.bind(index))
		_chips.append(chip)
	hide()


func set_compact(compact: bool) -> void:
	for chip: Button in _chips:
		chip.custom_minimum_size.y = 28.0 if compact else 30.0
	size = Vector2.ZERO


func refresh(states: Dictionary) -> Array[Vector2i]:
	var active: Array[Vector2i] = []
	_shown.clear()
	for pair: Dictionary in _definitions:
		var status: Dictionary = states.get(pair.id, {})
		if status.get("linked", false) and status.get("ready", false):
			active.append(Vector2i(pair.first, pair.second))
			_shown.append(pair)
	visible = not _shown.is_empty()
	for index: int in _chips.size():
		_chips[index].visible = index < _shown.size()
		if _chips[index].visible:
			_update_chip(_chips[index], _shown[index])
	return active


func _update_chip(chip: Button, pair: Dictionary) -> void:
	var value := UiParts.localized_decimal(String.num(pair.value, 4).trim_suffix(".0"))
	var effect := tr("resonance.effect." + pair.effect) % value
	var title := "%s · %s" % [UiParts.rune_name(pair.first_rune), UiParts.rune_name(pair.second_rune)]
	var color: Color = pair.second_rune.color
	chip.text = ("+" if pair.effect == "exponent_bonus" else "×") + value
	chip.accessibility_name = title
	chip.accessibility_description = effect
	chip.tooltip_text = effect
	if chip.get_meta(&"pair_id", "") == pair.id:
		return
	chip.set_meta(&"pair_id", pair.id)
	chip.add_theme_color_override(&"font_color", color.lightened(0.28))
	var frame := chip.get_theme_stylebox(&"normal", &"RuneDetailAction").duplicate() as StyleBoxTexture
	frame.modulate_color = color.lightened(0.43)
	for state: StringName in [&"normal", &"hover", &"pressed"]:
		chip.add_theme_stylebox_override(state, frame)


func _show_effect(index: int) -> void:
	var chip := _chips[index]
	effect_requested.emit(chip, chip.accessibility_name, chip.accessibility_description, _shown[index].second_rune.color)
