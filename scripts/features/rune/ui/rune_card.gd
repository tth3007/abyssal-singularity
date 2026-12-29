class_name RuneCard
extends PanelContainer

signal action_requested(id: String, kind: String)

var entry: Dictionary
var _kind := ""
var _title: Label
var _icon: RunePortrait
var _level: Label
var _ascension: Label
var _status: Label
var _power: Label
var _cycle_bar: RuneCycleBar
var _action: Button
var _ascend: Button
var _stack: VBoxContainer
var _info: HBoxContainer


func _ready() -> void:
	theme_type_variation = &"RuneDetailPanel"
	_stack = UiParts.stack(self, 3)
	var medallion_row := UiParts.row(_stack, 8)
	_icon = RunePortrait.new()
	_icon.custom_minimum_size = Vector2(50, 50)
	_icon.size_flags_vertical = SIZE_SHRINK_CENTER
	medallion_row.add_child(_icon)
	var details := UiParts.stack(medallion_row, 2)
	details.size_flags_horizontal = SIZE_EXPAND_FILL
	details.size_flags_vertical = SIZE_SHRINK_CENTER
	_build_title_row(details)
	_info = UiParts.row(details, 5)
	_power = UiParts.wrapped("", 14)
	_info.add_child(_power)
	_status = UiParts.wrapped("", 12, true)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_info.add_child(_status)
	_cycle_bar = RuneCycleBar.new()
	_stack.add_child(_cycle_bar)
	_build_actions()
	var ornament := Control.new()
	ornament.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(ornament)
	UiParts.trim_gem(ornament)


func _build_actions() -> void:
	var actions := UiParts.row(_stack, 4)
	_action = UiParts.button("")
	_action.size_flags_horizontal = SIZE_EXPAND_FILL
	_action.theme_type_variation = &"RuneDetailAction"
	_action.clip_text = true
	_action.pressed.connect(func() -> void: action_requested.emit(entry.id, _kind))
	_action.resized.connect(_fit_action)
	actions.add_child(_action)
	_ascend = UiParts.button("")
	_ascend.size_flags_horizontal = SIZE_EXPAND_FILL
	_ascend.theme_type_variation = &"RuneAscendAction"
	_ascend.icon = preload("res://assets/ui/icons/ascension.png")
	_ascend.add_theme_constant_override(&"icon_max_width", 23)
	_ascend.pressed.connect(func() -> void: action_requested.emit(entry.id, "ascend"))
	actions.add_child(_ascend)


func set_compact(compact: bool) -> void:
	theme_type_variation = &"ShortRunePanel" if compact else &"RuneDetailPanel"
	_icon.custom_minimum_size = Vector2.ONE * (32 if compact else 50)
	_title.add_theme_font_size_override(&"font_size", 15 if compact else 18)
	_stack.add_theme_constant_override(&"separation", 1 if compact else 4)
	_power.add_theme_font_size_override(&"font_size", 12 if compact else 14)
	_action.custom_minimum_size.y = 44 if compact else 48
	_ascend.custom_minimum_size.y = 44 if compact else 48


func _build_title_row(stack: VBoxContainer) -> void:
	var top := UiParts.row(stack, 5)
	_title = UiParts.wrapped("", 18)
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.size_flags_horizontal = SIZE_EXPAND_FILL
	top.add_child(_title)
	_level = _stat_chip(top, preload("res://assets/ui/icons/rune_level.svg"))
	_ascension = _stat_chip(top, preload("res://assets/ui/icons/ascension.png"))


func _stat_chip(parent: HBoxContainer, texture: Texture2D) -> Label:
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"HeaderStats"
	panel.size_flags_vertical = SIZE_SHRINK_CENTER
	parent.add_child(panel)
	var row := UiParts.row(panel, 3)
	row.add_child(UiParts.icon(texture, 16))
	var value := UiParts.label("", 12)
	row.add_child(value)
	return value


func refresh(rune: Dictionary, view: Dictionary) -> void:
	entry = rune
	var state: Dictionary = view.runes[entry.id]
	var quote: Dictionary = view.rune_actions[entry.id]
	var tint: Color = entry.color
	_title.text = UiParts.rune_name(entry)
	_icon.texture = entry.icon
	_icon.rim = tint
	_icon.queue_redraw()
	_icon.modulate = Color.WHITE if state.unlocked or quote.allowed else Color("#817388")
	_kind = "buy" if state.unlocked else "unlock"
	_refresh_stats(state, quote)
	_power.text = tr("rune.power_format") % UiParts.localized_number(state.power)
	_power.visible = state.unlocked
	_status.text = _status_text(state, quote, view.active)
	_status.visible = not _status.text.is_empty()
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if state.unlocked else HORIZONTAL_ALIGNMENT_LEFT
	_info.visible = _power.visible or _status.visible
	_cycle_bar.visible = state.unlocked
	_cycle_bar.refresh(state.phase, view.cycle_seconds.get(entry.id, -1.0), tint)
	_action.text = _action_text(quote)
	_action.tooltip_text = _action.text
	_action.accessibility_description = _status.text
	_action.disabled = not view.active or not quote.allowed or quote.maxed
	_fit_action()
	_ascend.text = tr("action.ascend")
	_ascend.disabled = not view.active or not state.unlocked or state.level != quote.cap or not quote.maxed
	_ascend.tooltip_text = tr("reset.below_cap") if _ascend.disabled else _ascend.text
	_ascend.accessibility_description = _ascend.tooltip_text


func _fit_action() -> void:
	var font := _action.get_theme_font(&"font")
	var width := font.get_string_size(_action.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	var available := _action.size.x - _action.get_theme_stylebox(&"normal").get_minimum_size().x
	var fitted := 14 if width <= 0.0 or available <= 0.0 else int(14 * available / width)
	_action.add_theme_font_size_override(&"font_size", clampi(fitted, 9, 14))


func _refresh_stats(state: Dictionary, quote: Dictionary) -> void:
	_level.text = "%d/%d" % [state.level, quote.cap]
	_level.tooltip_text = tr("rune.level_tooltip") % _level.text
	_level.accessibility_name = _level.tooltip_text
	_ascension.text = str(state.ascension)
	_ascension.tooltip_text = tr("rune.ascension_tooltip") % _ascension.text
	_ascension.accessibility_name = _ascension.tooltip_text


func _status_text(state: Dictionary, quote: Dictionary, active: bool) -> String:
	if not active:
		return tr("status.unavailable")
	if not state.unlocked:
		if quote.allowed:
			return tr("status.unlock_ready")
		return tr("rune.requires_format") % UiParts.localized_number(quote.cost)
	if quote.maxed:
		return tr("status.maxed")
	return "" if quote.allowed else tr("status.insufficient_essence")


func _action_text(quote: Dictionary) -> String:
	var cost := UiParts.localized_number(quote.cost)
	if _kind == "unlock":
		return tr("rune.unlock_format") % cost
	return tr("rune.buy_format") % [quote.count, cost]
