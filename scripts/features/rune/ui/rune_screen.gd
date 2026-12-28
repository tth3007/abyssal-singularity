class_name RuneScreen
extends VBoxContainer

signal mode_changed(mode: String)
signal action_requested(id: String, kind: String)
signal rebirth_requested

var mastery_milestones: Array[Dictionary] = []
var entries: Array[Dictionary] = []
var _orbit: RuneOrbit
var _orbit_toggle: Button
var _orbit_title: Label
var _orbit_count: Label
var _rebirth: Button
var _card: RuneCard
var _selected := 0
var _view: Dictionary
var _mode := "x1"


func _ready() -> void:
	var controls := UiParts.row(self)
	_orbit_title = UiParts.label("", 18)
	_orbit_title.size_flags_horizontal = SIZE_EXPAND_FILL
	controls.add_child(_orbit_title)
	_orbit_count = UiParts.label("", 13, true)
	controls.add_child(_orbit_count)
	_orbit_toggle = UiParts.button("")
	_orbit_toggle.add_theme_font_size_override(&"font_size", 22)
	_orbit_toggle.pressed.connect(_toggle_orbit)
	controls.add_child(_orbit_toggle)
	_orbit = RuneOrbit.new()
	_orbit.entries = entries
	_orbit.selected.connect(_select)
	add_child(_orbit)

	_card = RuneCard.new()
	_card.mastery_milestones = mastery_milestones
	_card.action_requested.connect(func(id: String, kind: String) -> void: action_requested.emit(id, kind))
	_card.mode_changed.connect(func(mode: String) -> void: mode_changed.emit(mode))
	add_child(_card)

	_rebirth = UiParts.button("")
	_rebirth.text = tr("action.rebirth")
	_rebirth.theme_type_variation = &"GoldAction"
	_rebirth.icon = preload("res://assets/ui/icons/rebirth.png")
	_rebirth.pressed.connect(func() -> void: rebirth_requested.emit())
	_rebirth.hide()
	add_child(_rebirth)


func refresh(view: Dictionary, mode: String, rebirth_ready: bool) -> void:
	_view = view
	_mode = mode
	_orbit_title.text = tr("orbit.title")
	var unlocked := 0
	for state: Dictionary in view.runes.values():
		unlocked += int(state.unlocked)
	_orbit_count.text = "%d/%d" % [unlocked, entries.size()]
	_rebirth.text = tr("action.rebirth")
	_rebirth.visible = rebirth_ready and view.active
	_refresh_selection()


func _select(index: int) -> void:
	_selected = index
	_refresh_selection()


func _refresh_selection() -> void:
	_update_orbit_label()
	_orbit.refresh(_view.runes, _view.rune_actions, _selected)
	var entry := entries[_selected]
	_card.refresh(entry, _view, _mode)


func _toggle_orbit() -> void:
	_orbit.visible = not _orbit.visible
	_update_orbit_label()


func _update_orbit_label() -> void:
	_orbit_toggle.text = "−" if _orbit.visible else "+"
	_orbit_toggle.tooltip_text = tr("orbit.hide" if _orbit.visible else "orbit.show")
	_orbit_toggle.accessibility_name = _orbit_toggle.tooltip_text
