class_name RuneScreen
extends VBoxContainer

signal mode_changed(mode: String)
signal action_requested(id: String, kind: String)
signal talent_requested
signal settings_requested
signal mastery_requested(entry: Dictionary)
signal detail_requested(entry: Dictionary)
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
var _control_header: VBoxContainer
var _compact_controls: HBoxContainer
var _buy_controls: HBoxContainer
var _rebirth_ready := false
var _compact := false
var _short := false
var _card: RuneCard
var _modes: Array[Button] = []
var _selected := 0
var _overview: PanelContainer
var _rows: Array[RuneOverviewRow] = []
var _list_scroll: ScrollContainer
var _view: Dictionary


func _ready() -> void:
	add_theme_constant_override(&"separation", 3)
	size_flags_vertical = SIZE_EXPAND_FILL
	_orbit = RuneOrbit.new()
	_orbit.entries = entries
	_orbit.talent_gate = talent_gate
	_orbit.talent_requested.connect(talent_requested.emit)
	_orbit.settings_requested.connect(settings_requested.emit)
	_orbit.selected.connect(_select)
	_orbit.rebirth_requested.connect(func() -> void: rebirth_requested.emit())
	add_child(_orbit)
	_pair_chips = RuneOrbitPairs.new()
	_orbit.add_child(_pair_chips)
	_pair_chips.configure(pair_definitions, entries, pair_capacity)
	_pair_chips.effect_requested.connect(resonance_effect_requested.emit)
	_build_overview()
	_card = RuneCard.new()
	_card.order = entries
	_card.action_requested.connect(func(id: String, kind: String) -> void: action_requested.emit(id, kind))
	_card.mastery_requested.connect(mastery_requested.emit)
	add_child(_card)
	_card.set_cycle_clock(cycle_remainder)
	_card.hide()


func _build_overview() -> void:
	_overview = UiParts.page_frame(self, true)
	var stack := UiParts.stack(_overview, 0)
	_build_controls(stack)
	stack.add_child(UiParts.diamond_rule(3.0))
	_list_scroll = ScrollContainer.new()
	_list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_list_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_RESERVE
	_list_scroll.size_flags_vertical = SIZE_EXPAND_FILL
	_list_scroll.scroll_deadzone = 8
	# Reserve the scroll rail in the fixed heading, so both grids stay aligned.
	var header := RuneOverviewRow.new()
	header.build_heading()
	var heading_inset := MarginContainer.new()
	heading_inset.add_theme_constant_override(&"margin_right", 9)
	heading_inset.add_child(header)
	stack.add_child(heading_inset)
	stack.add_child(UiParts.diamond_rule(3.0))
	stack.add_child(_list_scroll)
	var list := UiParts.stack(_list_scroll, 0)
	list.size_flags_horizontal = SIZE_EXPAND_FILL
	for index: int in entries.size():
		if index > 0:
			list.add_child(UiParts.diamond_rule(1.0))
		var row := RuneOverviewRow.new()
		list.add_child(row)
		row.cycle_remainder = cycle_remainder
		row.build(entries[index])
		row.detail_requested.connect(_select.bind(index))
		row.action_requested.connect(action_requested.emit)
		_rows.append(row)
	_list_scroll.get_v_scroll_bar().resized.connect(func() -> void:
		heading_inset.add_theme_constant_override(&"margin_right", roundi(_list_scroll.get_v_scroll_bar().size.x)))


func _build_controls(stack: VBoxContainer) -> void:
	var padding := MarginContainer.new()
	padding.add_theme_constant_override(&"margin_left", 8)
	padding.add_theme_constant_override(&"margin_right", 4)
	stack.add_child(padding)
	var header := UiParts.stack(padding, 1)
	_control_header = header
	_orbit_title = UiParts.label("", 13)
	_orbit_title.size_flags_horizontal = SIZE_EXPAND_FILL
	_orbit_title.size_flags_vertical = SIZE_SHRINK_CENTER
	_orbit_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_orbit_title.theme_type_variation = &"GildedHeading"
	_orbit_title.clip_text = true
	header.add_child(_orbit_title)
	var controls := UiParts.row(header, 3)
	_buy_controls = controls
	controls.alignment = BoxContainer.ALIGNMENT_CENTER
	_orbit_title.resized.connect(func() -> void: UiParts.fit_text(_orbit_title, _orbit_title.text, 13))
	var group := ButtonGroup.new()
	for mode: String in MODES:
		var label := "MAX" if mode == "max" else mode
		var button := UiParts.button(label)
		button.theme_type_variation = &"RuneBuyMode"
		button.custom_minimum_size = Vector2(44, 44)
		button.add_theme_font_size_override(&"font_size", 10)
		button.size_flags_vertical = SIZE_SHRINK_CENTER
		button.toggle_mode = true
		button.button_group = group
		button.pressed.connect(func() -> void: mode_changed.emit(mode))
		controls.add_child(button)
		_modes.append(button)
	_compact_controls = UiParts.row(header, 4)
	_compact_controls.hide()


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
	for row: RuneOverviewRow in _rows:
		row.refresh(view)


func set_compact(compact: bool, short: bool) -> void:
	if _compact == compact and _short == short:
		return
	_compact = compact
	_short = short
	add_theme_constant_override(&"separation", 1 if compact else 3)
	_card.set_compact(compact, short)
	_orbit.custom_minimum_size.y = 218 if compact else 296
	var target: Container = _compact_controls if short else _control_header
	if _orbit_title.get_parent() != target:
		_orbit_title.reparent(target, false)
		_buy_controls.reparent(target, false)
		if not short:
			_control_header.move_child(_orbit_title, 0)
			_control_header.move_child(_buy_controls, 1)
	_compact_controls.visible = short


func _select(index: int) -> void:
	_selected = index
	_refresh_selection()
	detail_requested.emit(entries[index])


func _refresh_selection() -> void:
	_orbit.refresh(_view, _selected, _rebirth_ready, _active_pairs)
	_card.refresh(entries[_selected], _view)
