class_name RuneCard
extends PanelContainer

signal action_requested(id: String, kind: String)
signal mode_changed(mode: String)

const MODES := ["x1", "x10", "x100", "max"]

var mastery_milestones: Array[Dictionary] = []
var _mastery: MasteryDetail
var entry: Dictionary
var _kind := ""
var _title: Label
var _icon: TextureRect
var _detail: Label
var _status: Label
var _power: Label
var _cycle: Label
var _phase: ProgressBar
var _action: Button
var _mode_row: HBoxContainer
var _modes: Array[Button] = []


func _ready() -> void:
	theme_type_variation = &"CompactPanel"
	var stack := UiParts.stack(self, 6)
	var top := UiParts.row(stack, 8)
	_icon = UiParts.icon(null, 48)
	top.add_child(_icon)
	var names := UiParts.stack(top, 2)
	names.size_flags_horizontal = SIZE_EXPAND_FILL
	_title = UiParts.label("", 17)
	names.add_child(_title)
	_detail = UiParts.wrapped("", 12, true)
	names.add_child(_detail)
	_status = UiParts.wrapped("", 12)
	stack.add_child(_status)
	_power = UiParts.wrapped("", 14)
	stack.add_child(_power)
	_cycle = UiParts.label("", 13, true)
	stack.add_child(_cycle)
	_phase = ProgressBar.new()
	_phase.show_percentage = false
	_phase.max_value = 1.0
	_phase.custom_minimum_size.y = 6
	stack.add_child(_phase)
	_build_modes(stack)
	_action = UiParts.button("")
	_action.pressed.connect(func() -> void: action_requested.emit(entry.id, _kind))
	stack.add_child(_action)
	_mastery = MasteryDetail.new()
	_mastery.thresholds = mastery_milestones
	stack.add_child(_mastery)


func _build_modes(parent: VBoxContainer) -> void:
	_mode_row = UiParts.row(parent, 4)
	_mode_row.alignment = BoxContainer.ALIGNMENT_END
	var group := ButtonGroup.new()
	for mode: String in MODES:
		var button := UiParts.button(mode.to_upper() if mode == "max" else mode)
		button.toggle_mode = true
		button.button_group = group
		button.pressed.connect(func() -> void: mode_changed.emit(mode))
		_mode_row.add_child(button)
		_modes.append(button)


func refresh(rune: Dictionary, view: Dictionary, mode: String) -> void:
	entry = rune
	var state: Dictionary = view.runes[entry.id]
	var quote: Dictionary = view.rune_actions[entry.id]
	_title.text = UiParts.rune_name(entry)
	_icon.texture = entry.icon
	_icon.modulate = Color.WHITE if state.unlocked or quote.allowed else Color("#8b8590")
	_kind = "unlock" if not state.unlocked else ("ascend" if quote.maxed else "buy")
	_detail.text = tr("rune.level_format") % [state.level, quote.cap, state.ascension]
	_power.text = tr("rune.power_format") % UiParts.number(state.power)
	_power.visible = state.unlocked
	_mastery.refresh(state.mastery)
	_status.text = _status_text(state, quote)
	_cycle.text = "%s · %s" % [tr("stat.cycle"), _cycle_text(view.cycle_seconds.get(entry.id, -1.0))]
	_phase.visible = state.unlocked
	_phase.value = state.phase
	_phase.accessibility_name = tr("stat.cycle")
	_phase.accessibility_description = _cycle.text
	_mode_row.visible = _kind == "buy"
	for index: int in MODES.size():
		_modes[index].set_pressed_no_signal(MODES[index] == mode)
	_action.text = _action_text(quote)
	_action.theme_type_variation = &"GoldAction" if quote.maxed else &"PrimaryAction"
	_action.disabled = not view.active or (not quote.allowed and not quote.maxed)


func _status_text(state: Dictionary, quote: Dictionary) -> String:
	if not state.unlocked:
		if quote.allowed:
			return tr("status.unlock_ready")
		return tr("rune.requires_format") % UiParts.number(quote.cost)
	if quote.maxed:
		return tr("status.maxed")
	return tr("status.unlocked" if quote.allowed else "status.insufficient_essence")


func _cycle_text(seconds: float) -> String:
	if seconds < 0.0:
		return tr("status.not_producing")
	var value := "%.1f" % (ceilf(seconds * 10.0) / 10.0)
	if TranslationServer.get_locale().begins_with("vi"):
		value = value.replace(".", ",")
	return tr("rune.cycle_seconds") % value


func _action_text(quote: Dictionary) -> String:
	if _kind == "ascend":
		return tr("action.ascend")
	if quote.cost.is_empty():
		return tr("action.buy")
	var cost := UiParts.number(quote.cost)
	if _kind == "unlock":
		return tr("rune.unlock_format") % cost
	if quote.count == 0:
		return tr("rune.cost_format") % cost
	return tr("rune.buy_format") % [quote.count, cost]
