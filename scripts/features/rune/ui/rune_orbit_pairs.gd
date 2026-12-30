class_name RuneOrbitPairs
extends Control

signal effect_requested(anchor: Button, title: String, effect: String, color: Color)

var _definitions: Array[Dictionary] = []
var _chips: Array[Button] = []
var _icons: Array[Array] = []
var _orbit: RuneOrbit
var _shown: Array[Dictionary] = []


func configure(definitions: Array, entries: Array[Dictionary], capacity: int) -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_orbit = get_parent() as RuneOrbit
	_orbit.resized.connect(_position_chips)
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
		chip.theme_type_variation = &"OrbitEffectChip"
		chip.custom_minimum_size = Vector2(48, 44)
		chip.set_size(chip.custom_minimum_size)
		var content := UiParts.row(chip, 2)
		content.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		content.alignment = BoxContainer.ALIGNMENT_CENTER
		content.mouse_filter = MOUSE_FILTER_IGNORE
		var first_icon := UiParts.icon(null, 16)
		var second_icon := UiParts.icon(null, 16)
		content.add_child(first_icon)
		content.add_child(second_icon)
		_icons.append([first_icon, second_icon])
		add_child(chip)
		chip.hide()
		chip.pressed.connect(_show_effect.bind(index))
		_chips.append(chip)
	_position_chips()
	hide()


func _position_chips() -> void:
	if _chips.is_empty():
		return
	var chip_size := _chips[0].size
	var stack_size := Vector2(chip_size.x, chip_size.y * _chips.size())
	var origin := Vector2.ZERO
	var bounds := Rect2(origin, stack_size)
	# At narrow widths use the shell padding and the empty space beside the
	# noninteractive toolbar title. The visible faces clear the toolbar trim.
	if _overlaps_rune(bounds):
		var padding := get_theme_constant(&"spacing_8", &"ShellTokens")
		var face_inset := _chips[0].get_theme_stylebox(&"normal") as StyleBoxTexture
		var trim_gap := get_theme_constant(&"spacing_4", &"ShellTokens")
		origin = Vector2(-padding, face_inset.expand_margin_top - trim_gap)
		bounds.position = origin
	# Keep the whole stack together if an unusually tight safe area needs more room.
	while _overlaps_rune(bounds) and bounds.end.y <= _orbit.size.y:
		bounds.position.y += 1
	if bounds.end.y > _orbit.size.y:
		bounds.position = origin
	for index: int in _chips.size():
		_chips[index].position = bounds.position + Vector2(0, index * chip_size.y)


func _overlaps_rune(bounds: Rect2) -> bool:
	for rune: RuneTarget in _orbit._buttons:
		var center := rune.position + rune.size * 0.5
		var closest := center.clamp(bounds.position, bounds.end)
		if rune._has_point(closest - rune.position):
			return true
	return false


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
			_update_chip(index, _shown[index])
	return active


func _update_chip(index: int, pair: Dictionary) -> void:
	var chip := _chips[index]
	var value := UiParts.localized_decimal(String.num(pair.value, 4).trim_suffix(".0"))
	var effect := tr("resonance.effect." + pair.effect) % value
	var title := "%s · %s" % [UiParts.rune_name(pair.first_rune), UiParts.rune_name(pair.second_rune)]
	var color: Color = pair.second_rune.color
	chip.accessibility_name = title
	chip.accessibility_description = effect
	chip.tooltip_text = effect
	if chip.get_meta(&"pair_id", "") == pair.id:
		return
	chip.set_meta(&"pair_id", pair.id)
	chip.set_meta(&"first_rune_icon", pair.first_rune.icon)
	_icons[index][0].texture = pair.first_rune.icon
	_icons[index][1].texture = pair.second_rune.icon
	var frame := chip.get_theme_stylebox(&"normal").duplicate() as StyleBoxTexture
	frame.modulate_color = color.lightened(0.43)
	for state: StringName in [&"normal", &"hover", &"pressed"]:
		chip.add_theme_stylebox_override(state, frame)


func _show_effect(index: int) -> void:
	var chip := _chips[index]
	effect_requested.emit(chip, chip.accessibility_name, chip.accessibility_description, _shown[index].second_rune.color)
