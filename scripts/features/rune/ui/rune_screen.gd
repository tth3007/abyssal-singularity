class_name RuneScreen
extends VBoxContainer

signal mode_changed(mode: String)
signal action_requested(id: String, kind: String)
signal talent_requested
signal mastery_requested(entry: Dictionary)
signal rebirth_requested
signal resonance_effect_requested(anchor: Button, title: String, effect: String, color: Color)

const MODES := ["x1", "x10", "x100", "max"]

var cycle_remainder: Callable
var entries: Array[Dictionary] = []
var pair_definitions: Array = []
var pair_capacity := 0
var talent_gate: int
var _pair_chips: RuneOrbitPairs
var _active_pairs: Array[Vector2i] = []
var _orbit: RuneOrbit
var _orbit_title: Label
var _rebirth_ready := false
var _compact := false
var _short := false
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
	_orbit.talent_gate = talent_gate
	_orbit.talent_requested.connect(talent_requested.emit)
	_orbit.selected.connect(_select)
	_orbit.rebirth_requested.connect(func() -> void: rebirth_requested.emit())
	add_child(_orbit)
	_pair_chips = RuneOrbitPairs.new()
	_orbit.add_child(_pair_chips)
	_pair_chips.configure(pair_definitions, entries, pair_capacity)
	_pair_chips.effect_requested.connect(resonance_effect_requested.emit)
	_card = RuneCard.new()
	_card.action_requested.connect(func(id: String, kind: String) -> void: action_requested.emit(id, kind))
	_card.mastery_requested.connect(mastery_requested.emit)
	add_child(_card)
	_card.set_cycle_clock(cycle_remainder)


func _build_controls() -> void:
	var trim := PanelContainer.new()
	trim.theme_type_variation = &"OrbitStrip"
	add_child(trim)
	var controls := UiParts.row(trim, 3)
	_orbit_title = UiParts.label("", 13)
	_orbit_title.size_flags_horizontal = SIZE_EXPAND_FILL
	_orbit_title.size_flags_vertical = SIZE_SHRINK_CENTER
	_orbit_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_orbit_title.theme_type_variation = &"GildedHeading"
	_orbit_title.clip_text = true
	controls.add_child(_orbit_title)
	_orbit_title.resized.connect(func() -> void: UiParts.fit_text(_orbit_title, _orbit_title.text, 13))
	var group := ButtonGroup.new()
	for mode: String in MODES:
		var label := "MAX" if mode == "max" else mode
		var button := UiParts.button(label)
		button.theme_type_variation = &"RuneBuyMode"
		button.custom_minimum_size.y = 44
		button.size_flags_vertical = SIZE_SHRINK_CENTER
		button.toggle_mode = true
		button.button_group = group
		button.pressed.connect(func() -> void: mode_changed.emit(mode))
		controls.add_child(button)
		_modes.append(button)


func refresh(view: Dictionary, mode: String, rebirth_ready: bool) -> void:
	_view = view
	var unlocked := 0
	for state: Dictionary in view.runes.values():
		unlocked += int(state.unlocked)
	UiParts.fit_text(_orbit_title, tr("orbit.title") % [unlocked, entries.size()], 13)
	for index: int in MODES.size():
		_modes[index].set_pressed_no_signal(MODES[index] == mode)
	_active_pairs = _pair_chips.refresh(view.get("pair_states", {}))
	_rebirth_ready = rebirth_ready
	_refresh_selection()


func set_compact(compact: bool, short: bool) -> void:
	if _compact == compact and _short == short:
		return
	_compact = compact
	_short = short
	add_theme_constant_override(&"separation", 1 if compact else 3)
	_card.set_compact(compact, short)


func _select(index: int) -> void:
	_selected = index
	_refresh_selection()


func _refresh_selection() -> void:
	_orbit.refresh(_view, _selected, _rebirth_ready, _active_pairs)
	_card.refresh(entries[_selected], _view)
