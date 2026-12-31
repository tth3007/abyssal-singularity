class_name PresentationDialog
extends Control

signal confirmed
signal dismissed

enum Mode { CONFIRMATION, REPORT, OFFLINE }
const PADDING := 12
const GAP := 5

var _top: HBoxContainer
var _actions: HBoxContainer
var _heading: Label
var _icon: TextureRect
var _body: Label
var _reward_chip: PanelContainer
var _reward_value: Label
var _summary: PanelContainer
var _summary_rows: Array[Label] = []
var _table: ComparisonTable
var _copy: VBoxContainer
var _close: Button
var _comparison := false
var _comparison_note := ""
var _reward_icon: TextureRect
var _cancel: Button
var _confirm: Button
var _claim: Button
var _panel: Panel
var _scroll: ScrollContainer

var _insets := Vector4.ZERO
var _compact_report := false
var _loading: CosmicProgress
var _extra: VBoxContainer
var _panel_content: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.016, 0.04, 0.78)
	add_child(shade)
	shade.gui_input.connect(_dismiss_outside)
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_panel = Panel.new()
	_panel.add_theme_stylebox_override(&"panel", get_theme_stylebox(&"panel", &"RuneDetailPanel"))
	add_child(_panel)
	UiParts.trim_gem(_panel)
	var margins := MarginContainer.new()
	for side: StringName in [&"margin_left", &"margin_top", &"margin_right", &"margin_bottom"]:
		margins.add_theme_constant_override(side, PADDING)
	_panel.add_child(margins)
	margins.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var stack := UiParts.stack(margins, GAP)
	_build_content(stack)
	_build_actions(stack)
	resized.connect(_layout)
	_layout()
	hide()


func _build_content(stack: VBoxContainer) -> void:
	_top = UiParts.row(stack, 8)
	UiParts.nebula_heading(_top)
	_icon = UiParts.icon(null, 34)
	_top.add_child(_icon)
	_heading = UiParts.wrapped("", 19)
	_heading.theme_type_variation = &"GildedHeading"
	_heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_top.add_child(_heading)
	_close = UiParts.close_button()
	_close.name = "CloseComparison"
	_close.pressed.connect(func() -> void: dismissed.emit())
	_top.add_child(_close)
	_close.hide()
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = SIZE_EXPAND_FILL
	_scroll.scroll_deadzone = 8
	stack.add_child(_scroll)
	_copy = UiParts.stack(_scroll, 5)
	_copy.size_flags_horizontal = SIZE_EXPAND_FILL
	_reward_chip = PanelContainer.new()
	_reward_chip.theme_type_variation = &"CompactPanel"
	_reward_chip.size_flags_horizontal = SIZE_SHRINK_CENTER
	_copy.add_child(_reward_chip)
	var reward_row := UiParts.row(_reward_chip, 5)
	_reward_icon = UiParts.icon(null, 21)
	reward_row.add_child(_reward_icon)
	_reward_value = UiParts.label("", 14)
	_reward_value.add_theme_color_override(&"font_color", Color("#c8f584"))
	reward_row.add_child(_reward_value)
	_reward_chip.hide()
	_table = ComparisonTable.new()
	_table.name = "ComparisonTable"
	_copy.add_child(_table)
	_table.hide()
	_summary = PanelContainer.new()
	_summary.theme_type_variation = &"CompactPanel"
	_copy.add_child(_summary)
	var summary_rows := UiParts.stack(_summary, GAP)
	for index: int in 2:
		var label := UiParts.wrapped("", 12)
		summary_rows.add_child(label)
		_summary_rows.append(label)
	_summary.hide()
	_extra = UiParts.stack(_copy, 0)
	_extra.hide()
	_body = UiParts.wrapped("", 14)
	_copy.add_child(_body)
	_loading = CosmicProgress.new()
	_loading.percent_label = true
	_loading.custom_minimum_size.y = 20
	_loading.accessibility_name = tr("offline.catching_up")
	_copy.add_child(_loading)
	_loading.hide()


func _build_actions(stack: VBoxContainer) -> void:
	_actions = UiParts.row(stack)
	_cancel = UiParts.button("")
	_cancel.theme_type_variation = &"CompactAction"
	_cancel.custom_minimum_size = Vector2(44, 44)
	_cancel.size_flags_horizontal = SIZE_SHRINK_CENTER
	_cancel.pressed.connect(func() -> void: dismissed.emit())
	_actions.add_child(_cancel)
	_confirm = UiParts.button("")
	_confirm.size_flags_horizontal = SIZE_SHRINK_CENTER
	_confirm.theme_type_variation = &"CompactConfirm"
	_confirm.custom_minimum_size = Vector2(44, 44)
	_confirm.pressed.connect(func() -> void: confirmed.emit())
	_actions.add_child(_confirm)
	_claim = UiParts.button("")
	_claim.name = "ClaimOfflineReward"
	_claim.theme_type_variation = &"CompactConfirm"
	_claim.custom_minimum_size.y = 44
	_claim.pressed.connect(func() -> void: dismissed.emit())
	_actions.add_child(_claim)
	_claim.hide()


func set_insets(insets: Vector4) -> void:
	_insets = insets
	_layout()


func show_details(title: String, body: String, icon: Texture2D, allow_confirm: bool, mode: Mode = Mode.CONFIRMATION) -> void:
	_comparison = false
	_extra.hide()
	_close.visible = mode != Mode.OFFLINE
	_close.accessibility_name = tr("action.close")
	_summary.hide()
	_table.hide()
	_heading.text = title
	_body.text = body
	UiParts.set_icon_art(_icon, icon)
	var report := mode != Mode.CONFIRMATION
	_compact_report = mode == Mode.OFFLINE
	_apply_report_style()
	_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if _compact_report else HORIZONTAL_ALIGNMENT_LEFT
	_cancel.text = tr("action.close" if report else "action.cancel")
	_confirm.text = tr("action.confirm")
	_actions.visible = not report or _compact_report
	_cancel.visible = not report
	_confirm.visible = not report
	_claim.text = tr("offline.claim")
	_claim.visible = _compact_report
	_confirm.disabled = not allow_confirm
	_layout()
	if not visible:
		_scroll.scroll_vertical = 0
		show()
	if _compact_report:
		if not _claim.has_focus():
			UiParts.grab_navigation_focus(_claim)
	else:
		UiParts.grab_navigation_focus(_close if report else _cancel)


func show_loading(fraction: float) -> void:
	if not _loading.is_visible_in_tree():
		_comparison = false
		_extra.hide()
		_compact_report = false
		_apply_report_style()
		_heading.text = tr("offline.catching_up")
		UiParts.set_icon_art(_icon, preload("res://assets/ui/concept/offline.png"))
		_close.hide()
		_actions.hide()
		_summary.hide()
		_table.hide()
		_body.hide()
		_loading.value = 0.0
		_loading.show()
		_scroll.scroll_vertical = 0
		_layout()
		show()
	_loading.display_fraction(fraction, true)


func show_offline(duration: String, gain: String) -> void:
	_copy.move_child(_reward_chip, -1)
	_reward_icon.texture = preload("res://assets/ui/concept/essence.png")
	_reward_value.text = "+" + gain
	_reward_value.tooltip_text = _reward_value.text
	_reward_value.accessibility_name = "%s · %s" % [tr("currency.essence"), _reward_value.text]
	show_details(tr("offline.title"), duration, preload("res://assets/ui/concept/offline.png"), false, Mode.OFFLINE)


func show_comparison(quote: Dictionary, error: String, busy: bool) -> void:
	_comparison = true
	_extra.hide()
	_compact_report = false
	_apply_report_style()
	_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_heading.text = quote.title
	UiParts.set_icon_art(_icon, quote.icon)
	_table.display(quote.rows, quote.get("divider_after", 0))
	_table.show()
	var summary: Array = quote.get("summary", [])
	_summary.visible = not summary.is_empty()
	for index: int in summary.size():
		_summary_rows[index].text = summary[index]
	_body.text = error if not error.is_empty() else quote.body
	_body.visible = not _body.text.is_empty()
	_close.accessibility_name = tr("action.close")
	_close.show()
	_cancel.text = tr("action.cancel")
	_confirm.text = tr(quote.action)
	_actions.visible = true
	_cancel.visible = true
	_confirm.visible = true
	_claim.hide()
	_comparison_note = quote.get("layout_note", _body.text)
	_confirm.disabled = not quote.ready or busy
	_layout()
	if not visible:
		_scroll.scroll_vertical = 0
		show()
		UiParts.grab_navigation_focus(_cancel)
	elif _confirm.disabled and _confirm.has_focus():
		UiParts.grab_navigation_focus(_cancel)


func show_panel(title: String, icon: Texture2D, body: String, content: Control, action := "", allow_confirm := false) -> void:
	_comparison = false
	_compact_report = false
	_apply_report_style()
	_table.hide()
	_summary.hide()
	_close.accessibility_name = tr("action.close")
	_close.show()
	_heading.text = title
	UiParts.set_icon_art(_icon, icon)
	_icon.visible = icon != null
	_body.text = body
	_body.visible = not body.is_empty()
	_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_extra.show()
	_panel_content = content
	for child: Control in _extra.get_children():
		child.visible = child == content
	_actions.visible = not action.is_empty()
	_cancel.visible = _actions.visible
	_cancel.text = tr("action.cancel")
	_claim.hide()
	_confirm.visible = _actions.visible
	_confirm.text = action
	_confirm.disabled = not allow_confirm
	_layout()
	if not visible:
		_scroll.scroll_vertical = 0
		show()
		UiParts.grab_navigation_focus(_cancel if _actions.visible else _close)
	elif _confirm.disabled and _confirm.has_focus():
		UiParts.grab_navigation_focus(_cancel)


func _apply_report_style() -> void:
	_top.show()
	_icon.show()
	_loading.hide()
	_body.show()
	_heading.clip_text = false
	_heading.autowrap_mode = TextServer.AUTOWRAP_OFF if _compact_report else TextServer.AUTOWRAP_WORD_SMART
	_heading.add_theme_font_size_override(&"font_size", 16 if _compact_report else 19)
	_icon.custom_minimum_size = Vector2.ONE * (41 if _compact_report else 34)
	_body.add_theme_font_size_override(&"font_size", 13 if _compact_report else 14)
	_reward_chip.visible = _compact_report
	_actions.alignment = BoxContainer.ALIGNMENT_CENTER
	_cancel.size_flags_horizontal = SIZE_SHRINK_CENTER


func _dismiss_outside(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT \
			and not event.pressed and not _loading.visible and not _compact_report:
		dismissed.emit()


func _layout() -> void:
	var start := Vector2(_insets.x, _insets.y) + Vector2(12, 12)
	var end := size - Vector2(_insets.z, _insets.w) - Vector2(12, 12)
	var available := (end - start).max(Vector2.ZERO)
	var width := minf(available.x, 380.0)
	var height := 120.0
	if _comparison:
		_fit_heading(width)
		height = _comparison_height(width)
	elif _extra.visible:
		width = minf(width, 318.0)
		_fit_heading(width)
		var body_width := width - PADDING * 2
		height = PADDING * 2 + _heading_height(body_width) + GAP
		height += _panel_content.get_combined_minimum_size().y + GAP
		if _body.visible:
			height += _text_height(_body, body_width, _body.text) + GAP * 2
		if _actions.visible:
			height += _actions.get_combined_minimum_size().y + GAP
	elif _compact_report:
		_fit_report(width)
		height = _report_height(width)
	_panel.size = Vector2(width, minf(available.y, height))
	_panel.position = start + (available - _panel.size) * 0.5


func _comparison_height(width: float) -> float:
	var body_width := width - PADDING * 2
	var height := PADDING * 2 + _heading_height(body_width) + GAP
	height += _table.get_combined_minimum_size().y + GAP + 12.0
	if _body.visible or not _comparison_note.is_empty():
		height += _text_height(_body, body_width, _comparison_note) + GAP + _body.get_theme_font(&"font").get_height(14)
	if _summary.visible:
		var frame := _summary.get_theme_stylebox(&"panel")
		var padding := frame.get_minimum_size()
		height += padding.y + GAP * 2
		for label: Label in _summary_rows:
			height += _text_height(label, body_width - padding.x, label.text)
	if _actions.visible:
		height += _actions.get_combined_minimum_size().y + GAP
	return height


func _fit_heading(width: float) -> void:
	_heading.autowrap_mode = TextServer.AUTOWRAP_OFF
	_heading.clip_text = true
	var available := _title_width(width - PADDING * 2)
	var font_size := 18
	while font_size > 9 and UiParts.text_width(_heading, font_size) > available:
		font_size -= 1
	_heading.add_theme_font_size_override(&"font_size", font_size)


func _fit_report(width: float) -> void:
	var title_width := _title_width(width - PADDING * 2)
	var chip := _reward_chip.get_theme_stylebox(&"panel")
	var reward_width := width - PADDING * 2 - chip.get_minimum_size().x - _reward_icon.custom_minimum_size.x - 8
	for label: Label in [_heading, _reward_value]:
		var limit := title_width if label == _heading else reward_width
		var font_size := 15 if label == _heading else 14
		while font_size > 8 and UiParts.text_width(label, font_size) > limit:
			font_size -= 1
		label.add_theme_font_size_override(&"font_size", font_size)


func _report_height(width: float) -> float:
	var body_width := width - PADDING * 2
	return PADDING * 2 + GAP * 2 + _heading_height(body_width) \
		+ _text_height(_body, body_width, _body.text) + _reward_chip.get_combined_minimum_size().y \
		+ _actions.get_combined_minimum_size().y + 10.0


func _heading_height(body_width: float) -> float:
	return maxf(maxf(_close.custom_minimum_size.y, _icon.custom_minimum_size.y),
		_text_height(_heading, _title_width(body_width), _heading.text))


func _title_width(body_width: float) -> float:
	var close_width := _close.custom_minimum_size.x if _close.visible else 0.0
	var gaps := 3 if _close.visible else 2
	return body_width - (_icon.custom_minimum_size.x if _icon.visible else 0.0) - close_width \
		- gaps * _top.get_theme_constant(&"separation")


func _text_height(label: Label, width: float, text: String) -> float:
	var font := label.get_theme_font(&"font")
	return font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT,
		maxf(width, 1.0), label.get_theme_font_size(&"font_size")).y
