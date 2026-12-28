class_name ResonancePairRow
extends PanelContainer

signal pressed

var pair: Dictionary
var first: Dictionary
var second: Dictionary
var action: Button
var _names: Label
var _effect: Label
var _status: Label
var _line: Label
var _pulse: Tween
var _was_active := false


func _ready() -> void:
	theme_type_variation = &"CompactPanel"
	var stack := UiParts.stack(self, 4)
	var top := UiParts.row(stack)
	top.add_child(UiParts.icon(first.icon, 32))
	_line = UiParts.label("", 17)
	top.add_child(_line)
	top.add_child(UiParts.icon(second.icon, 32))
	_names = UiParts.wrapped("", 14)
	top.add_child(_names)
	var footer := UiParts.row(stack, 8)
	var notes := UiParts.stack(footer, 3)
	notes.size_flags_horizontal = SIZE_EXPAND_FILL
	_effect = UiParts.wrapped("", 13)
	notes.add_child(_effect)
	_status = UiParts.wrapped("", 12, true)
	notes.add_child(_status)
	action = UiParts.button("")
	action.pressed.connect(func() -> void: pressed.emit())
	footer.add_child(action)


func refresh(view: Dictionary, enabled: bool, reduced_motion: bool) -> void:
	_names.text = "%s · %s" % [UiParts.rune_name(first), UiParts.rune_name(second)]
	var value := String.num(pair.value, 4)
	if TranslationServer.get_locale().begins_with("vi"):
		value = value.replace(".", ",")
	_effect.text = tr("resonance.effect." + pair.effect) % value
	var status := "resonance.available"
	if view.linked:
		status = "resonance.active" if view.ready else "resonance.dormant"
	elif not view.available:
		status = "resonance.no_slot"
	elif not view.ready:
		status = "resonance.waiting"
	_status.text = tr(status)
	var active: bool = view.linked and view.ready
	_line.text = "━" if view.linked else "┄"
	_line.modulate = Color("#79bb9d") if active else Color("#b1a6bf")
	action.text = tr("action.disconnect" if view.linked else "action.connect")
	action.disabled = not enabled or not view.available
	action.accessibility_name = "%s · %s" % [action.text, _names.text]
	action.accessibility_description = "%s · %s" % [_effect.text, _status.text]
	action.tooltip_text = action.accessibility_description
	if reduced_motion and _pulse != null:
		_pulse.kill()
		_line.scale = Vector2.ONE
	elif active and not _was_active and not reduced_motion:
		_pulse = create_tween()
		_pulse.tween_property(_line, "scale", Vector2(1.25, 1.25), 0.12)
		_pulse.tween_property(_line, "scale", Vector2.ONE, 0.2)
	_was_active = active
