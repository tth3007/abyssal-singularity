class_name RuneScreen
extends VBoxContainer

signal mode_changed(mode: String)
signal action_requested(id: String, kind: String)
signal rebirth_requested
signal resonance_effect_requested(anchor: Button, title: String, effect: String, color: Color)

const MODES := ["x1", "x10", "x100", "max"]

var entries: Array[Dictionary] = []
var pair_definitions: Array = []
var pair_capacity := 0
var _pair_chips: RuneOrbitPairs
var _active_pairs: Array[Vector2i] = []
var _orbit: RuneOrbit
var _orbit_title: Label
var _orbit_summary: VBoxContainer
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
	_orbit.selected.connect(_select)
	_orbit.rebirth_requested.connect(func() -> void: rebirth_requested.emit())
	add_child(_orbit)
	_card = RuneCard.new()
	_card.action_requested.connect(func(id: String, kind: String) -> void: action_requested.emit(id, kind))
	add_child(_card)


func _build_controls() -> void:
	var trim := PanelContainer.new()
	trim.theme_type_variation = &"OrbitStrip"
	add_child(trim)
	var controls := UiParts.row(trim, 3)
	var mark := UiParts.icon(preload("res://assets/ui/concept/essence.png"), 19)
	mark.size_flags_vertical = SIZE_SHRINK_CENTER
	controls.add_child(mark)
	_orbit_summary = UiParts.stack(controls, 0)
	_orbit_summary.size_flags_horizontal = SIZE_EXPAND_FILL
	_orbit_summary.size_flags_vertical = SIZE_SHRINK_CENTER
	_orbit_title = UiParts.label("", 17)
	_orbit_title.theme_type_variation = &"GildedHeading"
	_orbit_title.clip_text = true
	_orbit_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_orbit_title.add_theme_constant_override(&"line_spacing", -3)
	_orbit_summary.add_child(_orbit_title)
	_orbit_title.resized.connect(func() -> void: UiParts.fit_text(_orbit_title, _orbit_title.text, 17))
	_pair_chips = RuneOrbitPairs.new()
	_orbit_summary.add_child(_pair_chips)
	_pair_chips.configure(pair_definitions, entries, pair_capacity)
	_pair_chips.effect_requested.connect(resonance_effect_requested.emit)
	var group := ButtonGroup.new()
	for mode: String in MODES:
		var label := "MAX" if mode == "max" else mode
		var button := UiParts.button(label)
		button.theme_type_variation = &"RuneBuyMode"
		button.custom_minimum_size.x = 48
		button.size_flags_vertical = SIZE_SHRINK_CENTER
		button.add_theme_font_size_override(&"font_size", 12)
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
	UiParts.fit_text(_orbit_title, tr("orbit.title") % [unlocked, entries.size()], 17)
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
	for button: Button in _modes:
		button.custom_minimum_size.y = 36 if compact else 48
	_card.set_compact(compact, short)
	# The gaps at the orbit’s upper-left leave room for the compact effect column.
	_pair_chips.reparent(_orbit if compact else _orbit_summary, false)
	_pair_chips.set_compact(compact)
	_orbit_summary.size_flags_vertical = SIZE_SHRINK_BEGIN if compact else SIZE_SHRINK_CENTER
	if compact:
		_pair_chips.set_anchors_and_offsets_preset(PRESET_TOP_LEFT)
		_pair_chips.position = Vector2(0, -14)


func _select(index: int) -> void:
	_selected = index
	_refresh_selection()


func _refresh_selection() -> void:
	_orbit.refresh(_view, _selected, _rebirth_ready, _active_pairs)
	_card.refresh(entries[_selected], _view)
