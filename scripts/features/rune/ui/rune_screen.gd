class_name RuneScreen
extends VBoxContainer

signal mode_changed(mode: String)
signal action_requested(id: String, kind: String)
signal rebirth_requested

const MODES := ["x1", "x10", "x100", "max"]

var entries: Array[Dictionary] = []
var _cards: Array[RuneCard] = []
var _orbit: RuneOrbit
var _orbit_toggle: Button
var _rebirth: Button
var _modes: Array[Button] = []
var _orbit_chosen := false


func _ready() -> void:
	var controls := UiParts.row(self)
	_orbit_toggle = UiParts.button("")
	_orbit_toggle.add_theme_font_size_override(&"font_size", 13)
	_orbit_toggle.size_flags_horizontal = SIZE_EXPAND_FILL
	_orbit_toggle.pressed.connect(_toggle_orbit)
	controls.add_child(_orbit_toggle)
	_orbit = RuneOrbit.new()
	_orbit.entries = entries
	_rebirth = UiParts.button("")
	_rebirth.add_theme_font_size_override(&"font_size", 13)
	_rebirth.icon = preload("res://assets/ui/icons/rebirth.png")
	_rebirth.size_flags_horizontal = SIZE_EXPAND_FILL
	_rebirth.pressed.connect(func() -> void: rebirth_requested.emit())
	controls.add_child(_rebirth)
	add_child(_orbit)
	get_viewport().size_changed.connect(_fit_orbit)
	_fit_orbit()
	var modes := UiParts.row(self)
	var group := ButtonGroup.new()
	for mode: String in MODES:
		var button := UiParts.button(mode.to_upper() if mode == "max" else mode)
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		button.toggle_mode = true
		button.button_group = group
		button.pressed.connect(func() -> void: mode_changed.emit(mode))
		modes.add_child(button)
		_modes.append(button)
	for entry: Dictionary in entries:
		var card := RuneCard.new()
		card.name = entry.id
		card.entry = entry
		card.action_requested.connect(func(id: String, kind: String) -> void: action_requested.emit(id, kind))
		add_child(card)
		_cards.append(card)


func refresh(view: Dictionary, mode: String, rebirth_ready: bool) -> void:
	_update_orbit_label()
	_orbit.refresh(view.runes)
	_rebirth.text = tr("action.rebirth") if rebirth_ready else tr("reset.rebirth_preview")
	_rebirth.theme_type_variation = &"GoldAction" if rebirth_ready else &"PrimaryAction"
	_rebirth.disabled = not view.active
	for index: int in MODES.size():
		_modes[index].set_pressed_no_signal(MODES[index] == mode)
	for card: RuneCard in _cards:
		var id: String = card.entry.id
		card.refresh(view.runes[id], view.rune_actions[id], view.active)


func _toggle_orbit() -> void:
	_orbit_chosen = true
	_orbit.visible = not _orbit.visible
	_update_orbit_label()


func _fit_orbit() -> void:
	if not _orbit_chosen:
		_orbit.visible = get_viewport_rect().size.y >= 640
		_update_orbit_label()


func _update_orbit_label() -> void:
	_orbit_toggle.text = tr("orbit.hide" if _orbit.visible else "orbit.show")
