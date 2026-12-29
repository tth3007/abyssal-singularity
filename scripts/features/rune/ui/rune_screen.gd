class_name RuneScreen
extends VBoxContainer

signal mode_changed(mode: String)
signal action_requested(id: String, kind: String)
signal rebirth_requested

const MODES := ["x1", "x10", "x100", "max"]

var mastery_milestones: Array[Dictionary] = []
var entries: Array[Dictionary] = []
var _orbit: RuneOrbit
var _orbit_toggle: Button
var _orbit_title: Label
var _orbit_count: Label
var _rebirth_ready := false
var _compact := false
var _card: RuneCard
var _modes: Array[Button] = []
var _selected := 0
var _view: Dictionary


func _ready() -> void:
	add_theme_constant_override(&"separation", 3)
	size_flags_vertical = SIZE_EXPAND_FILL
	_build_controls()
	_orbit = RuneOrbit.new()
	_orbit.entries = entries
	_orbit.selected.connect(_select)
	add_child(_orbit)
	_card = RuneCard.new()
	_card.mastery_milestones = mastery_milestones
	_card.action_requested.connect(func(id: String, kind: String) -> void: action_requested.emit(id, kind))
	add_child(_card)
	_card.rebirth_requested.connect(func() -> void: rebirth_requested.emit())
	var spacer := Control.new()
	spacer.size_flags_vertical = SIZE_EXPAND_FILL
	add_child(spacer)
	spacer.hide()
	_orbit.visibility_changed.connect(func() -> void: spacer.visible = not _orbit.visible)


func _build_controls() -> void:
	var controls := UiParts.row(self, 3)
	var summary := UiParts.stack(controls, 0)
	summary.size_flags_horizontal = SIZE_EXPAND_FILL
	summary.size_flags_vertical = SIZE_SHRINK_CENTER
	_orbit_title = UiParts.wrapped("", 12)
	_orbit_title.add_theme_constant_override(&"line_spacing", -3)
	summary.add_child(_orbit_title)
	_orbit_count = UiParts.label("", 11, true)
	summary.add_child(_orbit_count)
	_orbit_toggle = UiParts.button("")
	_orbit_toggle.theme_type_variation = &"OrbitToggle"
	_orbit_toggle.size_flags_vertical = SIZE_SHRINK_CENTER
	_orbit_toggle.add_theme_font_size_override(&"font_size", 19)
	_orbit_toggle.pressed.connect(_toggle_orbit)
	controls.add_child(_orbit_toggle)
	var group := ButtonGroup.new()
	for mode: String in MODES:
		var label := "MAX" if mode == "max" else "×" + mode.substr(1)
		var button := UiParts.button(label)
		button.theme_type_variation = &"RuneBuyMode"
		button.size_flags_vertical = SIZE_SHRINK_CENTER
		button.add_theme_font_size_override(&"font_size", 12)
		button.toggle_mode = true
		button.button_group = group
		button.pressed.connect(func() -> void: mode_changed.emit(mode))
		controls.add_child(button)
		_modes.append(button)


func refresh(view: Dictionary, mode: String, rebirth_ready: bool) -> void:
	_view = view
	_orbit_title.text = tr("orbit.title")
	var unlocked := 0
	for state: Dictionary in view.runes.values():
		unlocked += int(state.unlocked)
	_orbit_count.text = "%d/%d" % [unlocked, entries.size()]
	for index: int in MODES.size():
		_modes[index].set_pressed_no_signal(MODES[index] == mode)
	_rebirth_ready = rebirth_ready
	_update_orbit_label()
	_refresh_selection()


func set_compact(compact: bool) -> void:
	if _compact == compact:
		return
	_compact = compact
	_orbit.custom_minimum_size.y = 192.0 if compact else RuneOrbit.MINIMUM_HEIGHT
	_card.set_compact(compact)


func _select(index: int) -> void:
	_selected = index
	_refresh_selection()


func _refresh_selection() -> void:
	_orbit.refresh(_view, _selected)
	_card.refresh(entries[_selected], _view, _rebirth_ready)


func _toggle_orbit() -> void:
	_orbit.visible = not _orbit.visible
	_update_orbit_label()


func _update_orbit_label() -> void:
	_orbit_toggle.text = "−" if _orbit.visible else "+"
	_orbit_toggle.tooltip_text = tr("orbit.hide" if _orbit.visible else "orbit.show")
	_orbit_toggle.accessibility_name = _orbit_toggle.tooltip_text
