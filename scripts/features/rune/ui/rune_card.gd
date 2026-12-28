class_name RuneCard
extends PanelContainer

signal action_requested(id: String, kind: String)

var entry: Dictionary
var _kind := ""
var _title: Label
var _detail: Label
var _status: Label
var _power: Label
var _phase: ProgressBar
var _action: Button
var _buy_art: TextureRect
var _max_art: TextureRect


func _ready() -> void:
	theme_type_variation = &"CompactPanel"
	UiParts.art(self, preload("res://assets/ui/frames/rune_card.png"), 0.16)
	var stack := UiParts.stack(self, 4)
	var top := UiParts.row(stack, 8)
	top.add_child(UiParts.icon(entry.icon, 39))
	var names := UiParts.stack(top, 0)
	names.size_flags_horizontal = SIZE_EXPAND_FILL
	_title = UiParts.label("", 16)
	names.add_child(_title)
	_detail = UiParts.wrapped("", 12, true)
	names.add_child(_detail)
	_status = UiParts.wrapped("", 12)
	stack.add_child(_status)
	_power = UiParts.wrapped("", 13, true)
	stack.add_child(_power)
	_phase = ProgressBar.new()
	_phase.show_percentage = false
	_phase.max_value = 1.0
	_phase.custom_minimum_size.y = 4
	_phase.accessibility_name = tr("stat.phase")
	stack.add_child(_phase)
	_action = UiParts.button("")
	_action.pressed.connect(func() -> void: action_requested.emit(entry.id, _kind))
	stack.add_child(_action)
	_buy_art = UiParts.art(_action, preload("res://assets/ui/frames/buy_button.png"), 0.13)
	_max_art = UiParts.art(_action, preload("res://assets/ui/frames/max_button.png"), 0.13)


func refresh(state: Dictionary, quote: Dictionary, active: bool) -> void:
	_title.text = UiParts.rune_name(entry)
	_kind = "unlock" if not state.unlocked else ("ascend" if quote.maxed else "buy")
	_detail.text = tr("rune.level_format") % [state.level, quote.cap, state.ascension] if state.unlocked else ""
	_detail.visible = state.unlocked
	_power.text = tr("rune.power_format") % UiParts.number(state.power) if state.unlocked else ""
	_power.visible = state.unlocked
	_phase.visible = state.unlocked
	_phase.value = state.phase
	var status := "status.locked"
	if quote.maxed:
		status = "status.maxed"
	elif quote.allowed:
		status = "status.affordable" if state.unlocked else "status.unlock_ready"
	elif not quote.cost.is_empty():
		status = "status.insufficient_essence" if state.unlocked else "status.locked"
	else:
		status = "status.unavailable"
	_status.text = tr(status)
	if state.unlocked and not quote.maxed:
		_status.text = tr("rune.unlocked_format") % _status.text
	_action.text = _action_text(quote)
	_action.theme_type_variation = &"GoldAction" if quote.maxed else &"PrimaryAction"
	_buy_art.visible = not quote.maxed and quote.allowed
	_max_art.visible = quote.maxed
	_action.disabled = not active or (not quote.allowed and not quote.maxed)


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
