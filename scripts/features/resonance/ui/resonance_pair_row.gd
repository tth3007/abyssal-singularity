class_name ResonancePairRow
extends PanelContainer

signal pressed

const LEAF := Color("#91d6bc")
const QUIET := Color("#6c587e")

var pair: Dictionary
var first: Dictionary
var second: Dictionary
var action: Button
var _names: Label
var _effect: Label
var _status: Label
var _line: Control
var _first_icon: TextureRect
var _second_icon: TextureRect
var _seals: Array[SealOverlay] = []
var _pulse: Tween
var _active_frame: StyleBoxTexture
var _was_active := false
var _linked := false


func _ready() -> void:
	theme_type_variation = &"ProgressionPair"
	_active_frame = get_theme_stylebox(&"panel").duplicate() as StyleBoxTexture
	_active_frame.modulate_color = Color("#abedd8")
	var stack := UiParts.stack(self, 0)
	_build_pair(stack)
	var footer := UiParts.row(stack, 5)
	_status = UiParts.wrapped("", 12, true)
	_status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	footer.add_child(_status)
	action = UiParts.button("")
	action.theme_type_variation = &"ProgressionAction"
	action.custom_minimum_size.x = 88
	action.pressed.connect(func() -> void: pressed.emit())
	footer.add_child(action)


func _build_pair(parent: VBoxContainer) -> void:
	var top := UiParts.row(parent, 7)
	var portraits := UiParts.row(top, 1)
	portraits.size_flags_vertical = SIZE_SHRINK_CENTER
	_first_icon = UiParts.icon(first.icon, 30)
	portraits.add_child(_first_icon)
	_line = Control.new()
	_line.custom_minimum_size = Vector2(16, 18)
	_line.mouse_filter = MOUSE_FILTER_IGNORE
	_line.draw.connect(_draw_link)
	portraits.add_child(_line)
	_second_icon = UiParts.icon(second.icon, 30)
	portraits.add_child(_second_icon)
	for icon: TextureRect in [_first_icon, _second_icon]:
		var seal := SealOverlay.new()
		icon.add_child(seal)
		seal.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		_seals.append(seal)
	var details := UiParts.stack(top, 1)
	details.size_flags_horizontal = SIZE_EXPAND_FILL
	_names = UiParts.wrapped("", 15)
	details.add_child(_names)
	_effect = UiParts.wrapped("", 13)
	details.add_child(_effect)


func refresh(view: Dictionary, enabled: bool, reduced_motion: bool, runes: Dictionary) -> void:
	_names.text = "%s · %s" % [UiParts.rune_name(first), UiParts.rune_name(second)]
	_effect.text = tr("resonance.effect." + pair.effect) % UiParts.localized_decimal(String.num(pair.value, 4))
	_linked = view.linked
	var active: bool = view.linked and view.ready
	var accent: Color = second.color.lightened(0.26)
	_effect.add_theme_color_override(&"font_color", LEAF if active else accent)
	_status.text = tr(_status_key(view))
	_status.add_theme_color_override(&"font_color", LEAF if active else Color("#b1a6bf"))
	for index: int in _seals.size():
		var unlocked: bool = runes[pair.rune_ids[index]].unlocked
		var icon := _seals[index].get_parent() as TextureRect
		icon.self_modulate.a = 1.0 if unlocked else 0.79
		_seals[index].display(SealOverlay.State.OPEN if unlocked else SealOverlay.State.SEALED, reduced_motion)
	action.text = tr("action.disconnect" if view.linked else "action.connect")
	action.disabled = not enabled or not view.available
	action.accessibility_name = "%s · %s" % [action.text, _names.text]
	action.accessibility_description = "%s · %s" % [_effect.text, _status.text]
	action.tooltip_text = action.accessibility_description
	_refresh_link(active, reduced_motion)


func _status_key(view: Dictionary) -> String:
	if view.linked:
		return "resonance.active" if view.ready else "resonance.dormant"
	if not view.available:
		return "resonance.no_slot"
	return "resonance.available" if view.ready else "resonance.waiting"


func _refresh_link(active: bool, reduced_motion: bool) -> void:
	if active != _was_active:
		if active:
			add_theme_stylebox_override(&"panel", _active_frame)
		else:
			remove_theme_stylebox_override(&"panel")
	_line.pivot_offset = _line.size * 0.5
	if (reduced_motion or not active) and _pulse != null:
		_pulse.kill()
		_pulse = null
		_line.scale = Vector2.ONE
	elif active and not _was_active and not reduced_motion:
		_pulse = create_tween()
		_pulse.tween_property(_line, "scale", Vector2(1.25, 1.25), 0.12)
		_pulse.tween_property(_line, "scale", Vector2.ONE, 0.2)
	_was_active = active
	_line.queue_redraw()


func _draw_link() -> void:
	var center := _line.size * 0.5
	var start := Vector2(0, center.y)
	var end := Vector2(_line.size.x, center.y)
	if _was_active:
		_line.draw_line(start, end, LEAF, 2.0, true)
		_line.draw_circle(center, 3.2, LEAF, true, -1.0, true)
	elif _linked:
		_line.draw_line(start, end, QUIET.lightened(0.3), 2.0, true)
	else:
		_line.draw_dashed_line(start, end, QUIET, 1.0, 3.0, true, true)
