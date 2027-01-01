class_name RuneCard
extends PanelContainer

signal action_requested(id: String, kind: String)
signal mastery_requested(entry: Dictionary)

var entry: Dictionary
var order: Array[Dictionary] = []
var _kind := ""
var _title: Label
var _icon: RunePortrait
var _level: Label
var _ascension: Label
var _status: Label
var _rank_reason: Label
var _power: Label
var _cycle_bar: RuneCycleBar
var _action: Button
var _action_prefix: Label
var _action_price: Label
var _price_icon: TextureRect
var _price_row: HBoxContainer
var _ascend: Button
var _mastery: Button
var _mastery_icon: TextureRect
var _stack: VBoxContainer
var _info: HBoxContainer
var _details: VBoxContainer
var _title_row: HBoxContainer
var _stat_row: HBoxContainer


func _ready() -> void:
	theme_type_variation = &"SelectedRunePanel"
	_stack = UiParts.stack(self, 3)
	var medallion_row := UiParts.row(_stack, 8)
	_icon = RunePortrait.new()
	_icon.custom_minimum_size = Vector2(53, 53)
	_icon.size_flags_vertical = SIZE_SHRINK_CENTER
	medallion_row.add_child(_icon)
	_details = UiParts.stack(medallion_row, 0)
	_details.size_flags_horizontal = SIZE_EXPAND_FILL
	_details.size_flags_vertical = SIZE_SHRINK_CENTER
	_build_title_row(_details)
	_info = UiParts.row(_details, 5)
	_power = UiParts.label("", 14)
	_power.clip_text = true
	_power.size_flags_horizontal = SIZE_EXPAND_FILL
	_power.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_power.resized.connect(_fit_power)
	_info.add_child(_power)
	_status = UiParts.wrapped("", 12, true)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_info.add_child(_status)
	_cycle_bar = RuneCycleBar.new()
	_details.add_child(_cycle_bar)
	_cycle_bar.remaining.reparent(_info, false)
	_cycle_bar.remaining.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_build_actions()
	_rank_reason = UiParts.wrapped("", 12)
	_rank_reason.modulate = Color("#ffd273")
	_rank_reason.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stack.add_child(_rank_reason)
	_rank_reason.hide()


func set_cycle_clock(read_remainder: Callable) -> void:
	_cycle_bar.read_remainder = read_remainder


func _build_actions() -> void:
	var actions := UiParts.row(_stack, 4)
	_action = UiParts.button("")
	_action.size_flags_horizontal = SIZE_EXPAND_FILL
	_action.theme_type_variation = &"CompactAction"
	_action.clip_text = true

	_action.pressed.connect(func() -> void: action_requested.emit(entry.id, _kind))
	actions.add_child(_action)
	_build_price_row()
	_action.resized.connect(_fit_action)
	_ascend = UiParts.button("")
	_ascend.size_flags_horizontal = SIZE_EXPAND_FILL
	_ascend.theme_type_variation = &"CompactConfirm"
	_ascend.pressed.connect(func() -> void: action_requested.emit(entry.id, "ascend"))
	actions.add_child(_ascend)
	var amber := (_ascend.get_theme_stylebox(&"disabled") as StyleBoxTexture).duplicate() as StyleBoxTexture
	amber.modulate_color = Color("#ffe0a1")
	for style: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed"]:
		_ascend.add_theme_stylebox_override(style, amber)



func _build_price_row() -> void:
	for key: StringName in [&"font_color", &"font_pressed_color", &"font_hover_color",
			&"font_hover_pressed_color", &"font_focus_color", &"font_disabled_color"]:
		_action.add_theme_color_override(key, Color.TRANSPARENT)
	_price_row = UiParts.row(_action, 4)
	_price_row.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_price_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_price_row.mouse_filter = MOUSE_FILTER_IGNORE
	_action_prefix = UiParts.label("", 14)
	_action_price = UiParts.label("", 14)
	_price_row.add_child(_action_prefix)
	_price_icon = UiParts.icon(preload("res://assets/ui/concept/essence.png"), 15)
	_price_row.add_child(_price_icon)
	_price_row.add_child(_action_price)


func set_compact(compact: bool, short: bool) -> void:
	theme_type_variation = &"ShortRunePanel" if compact else &"SelectedRunePanel"
	var portrait_size := 40.0 if short else 53.0
	_icon.custom_minimum_size = Vector2.ONE * portrait_size
	_fit_title()
	_stack.add_theme_constant_override(&"separation", 1 if compact else 4)
	_fit_power()
	_action.custom_minimum_size.y = 44 if compact else 48
	_ascend.custom_minimum_size.y = 44 if compact else 48


func _build_title_row(stack: VBoxContainer) -> void:
	_title = UiParts.label("", 16)
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.clip_text = true
	_title.size_flags_horizontal = SIZE_EXPAND_FILL
	_title.theme_type_variation = &"GildedHeading"
	_title_row = UiParts.row(stack, 6)
	_title_row.custom_minimum_size.y = 24
	_title_row.resized.connect(_fit_title)
	_title_row.draw.connect(_draw_title_rule)
	_title_row.add_child(_title)
	_stat_row = UiParts.row(stack, 4)
	_stat_row.resized.connect(_fit_title)
	_level = _stat_chip(_stat_row, preload("res://assets/ui/icons/rune_detail_level.png"))
	_ascension = _stat_chip(_stat_row, preload("res://assets/ui/icons/rune_detail_ascension.png"))
	_mastery = UiParts.button("")
	_mastery.name = "MasteryAction"
	_mastery.flat = true
	_mastery.custom_minimum_size = Vector2(44, 44)
	_mastery.pressed.connect(func() -> void: mastery_requested.emit(entry))
	_stat_row.add_child(_mastery)
	_mastery_icon = UiParts.icon(null, 0)
	_mastery.add_child(_mastery_icon)
	_mastery_icon.set_anchors_and_offsets_preset(PRESET_CENTER)
	_mastery_icon.offset_left = -13
	_mastery_icon.offset_right = 13
	_mastery_icon.offset_top = -13
	_mastery_icon.offset_bottom = 13
	_mastery.hide()


func _stat_chip(parent: HBoxContainer, texture: Texture2D) -> Label:
	var row := UiParts.row(parent, 2)
	row.size_flags_vertical = SIZE_SHRINK_CENTER
	var icon := UiParts.icon(texture, 18)
	icon.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(icon)
	var value := UiParts.label("", 12)
	value.clip_text = true
	value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(value)
	return value


func _draw_title_rule() -> void:
	var y := _title_row.size.y - 0.5
	_title_row.draw_line(Vector2(0.0, y), Vector2(_title_row.size.x * 0.72, y),
		Color(entry.get("color", Color("#865aab")), 0.43), 1.0, true)


func refresh(rune: Dictionary, view: Dictionary) -> void:
	if entry.get("id") != rune.id:
		_title_row.queue_redraw()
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
	_fit_title()
	_power.text = tr("rune.power_format") % UiParts.localized_number(state.power)
	_fit_power()
	_power.visible = state.unlocked
	_status.text = _status_text(state, quote, view.active, view.runes)
	_status.visible = not state.unlocked
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if state.unlocked else HORIZONTAL_ALIGNMENT_LEFT
	_info.visible = _power.visible or _status.visible
	_cycle_bar.visible = state.unlocked
	_cycle_bar.remaining.visible = state.unlocked
	var timing: Dictionary = view.cycle_timing.get(entry.id, {})
	_cycle_bar.refresh(state.phase, timing, tint, view.active, view.reduced_motion)
	_action.text = _action_text(quote)
	_action.tooltip_text = _action.text
	_action.accessibility_description = _status.text
	_action.disabled = not view.active or not quote.allowed or quote.maxed
	_action_price.text = "" if quote.maxed else UiParts.localized_number(quote.cost)
	_price_icon.visible = not quote.maxed
	_action_prefix.text = _action.text.trim_suffix(_action_price.text).strip_edges()
	_price_row.modulate = Color(0.71, 0.68, 0.76) if _action.disabled else Color.WHITE
	_fit_action()
	var rank_maxed: bool = quote.get("rank_maxed", false)
	_ascend.text = tr("rune.rank_maxed" if rank_maxed else "action.ascend")
	_ascend.disabled = not quote.ascend_allowed or rank_maxed
	_ascend.tooltip_text = rank_tooltip(quote) if rank_maxed else (tr("reset.below_cap") if _ascend.disabled else _ascend.text)
	_ascend.accessibility_description = _ascend.tooltip_text
	_rank_reason.visible = state.unlocked and rank_maxed
	_rank_reason.text = rank_tooltip(quote) if rank_maxed else ""
	var mastery: Dictionary = view.get("mastery_details", {}).get(entry.id, {})
	_mastery.visible = not mastery.is_empty()
	_mastery_icon.texture = MasteryBadges.TEXTURES.get(mastery.get("tier", ""), MasteryBadges.NEUTRAL)
	_fit_title()
	_mastery.disabled = not view.active
	_mastery.tooltip_text = tr("stat.mastery") if mastery.is_empty() else tr("mastery.action") % [
		tr("stat.mastery"), roundi(mastery.bonus * 100)]
	_mastery.accessibility_name = _mastery.tooltip_text


func _fit_title() -> void:
	UiParts.fit_text(_title, _title.text, 16)
	var fixed_width := 44.0 # Two icons, internal gaps and gap between chips.
	if _mastery.visible:
		fixed_width += _mastery.custom_minimum_size.x + 4
	UiParts.fit_inline([_level, _ascension], [12, 12], _stat_row.size.x - fixed_width)

func _fit_power() -> void:
	UiParts.fit_text(_power, _power.text, 12 if theme_type_variation == &"ShortRunePanel" else 14)


func _fit_action() -> void:
	var font := _action.get_theme_font(&"font")
	var width := font.get_string_size(_action.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	var available := _action.size.x - _action.get_theme_stylebox(&"normal").get_minimum_size().x - 23.0
	var fitted := 14 if width <= 0.0 or available <= 0.0 else int(14 * available / width)
	for caption: Label in [_action_prefix, _action_price]:
		caption.add_theme_font_size_override(&"font_size", clampi(fitted, 9, 14))


func _refresh_stats(state: Dictionary, quote: Dictionary) -> void:
	_level.text = "%d/%d" % [state.level, quote.cap]
	_level.tooltip_text = tr("rune.level_tooltip") % _level.text
	_level.accessibility_name = _level.tooltip_text
	_ascension.text = "%d/%d" % [state.ascension, quote.rank_cap] if quote.has("rank_cap") else str(state.ascension)
	_ascension.tooltip_text = tr("rune.ascension_tooltip") % _ascension.text
	_ascension.accessibility_name = _ascension.tooltip_text


func _status_text(state: Dictionary, quote: Dictionary, active: bool, runes: Dictionary) -> String:
	if not active:
		return tr("status.unavailable")
	if not state.unlocked:
		if quote.allowed:
			return tr("status.unlock_ready")
		for index: int in range(1, order.size()):
			if order[index].id == entry.id and not runes[order[index - 1].id].unlocked:
				return tr("rune.requires_previous") % UiParts.rune_name(order[index - 1])
		return tr("rune.requires_format") % UiParts.localized_number(quote.cost)
	if quote.maxed:
		return tr("status.maxed")
	return ""


func _action_text(quote: Dictionary) -> String:
	if quote.maxed:
		return "MAX"
	var cost := UiParts.localized_number(quote.cost)
	if _kind == "unlock":
		return tr("rune.unlock_format") % cost
	return tr("rune.buy_format") % [quote.count, cost]


static func rank_tooltip(quote: Dictionary) -> String:
	var stage: int = quote.get("next_rank_stage", 0)
	return TranslationServer.translate("rune.rank_stage") % stage if stage > 0 else TranslationServer.translate("status.maxed")
