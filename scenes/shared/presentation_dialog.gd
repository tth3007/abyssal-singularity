class_name PresentationDialog
extends Control

signal confirmed
signal dismissed

enum Mode { CONFIRMATION, REPORT, OFFLINE }
const PADDING := 12
const GAP := 10

var _top: HBoxContainer
var _offline_header: VBoxContainer
var _offline_icon: TextureRect
var _offline_title: Label
var _actions: HBoxContainer
var _heading: Label
var _icon: TextureRect
var _body: Label
var _reward_row: HBoxContainer
var _reward_value: Label
var _intro: Label
var _table: ComparisonTable
var _copy: VBoxContainer
var _close: Button
var _comparison := false
var _cancel: Button
var _confirm: Button
var _panel: Panel
var _scroll: ScrollContainer

var _insets := Vector4.ZERO
var _compact_report := false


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
	_offline_header = UiParts.stack(stack, 0)
	UiParts.nebula_heading(_offline_header)
	_offline_icon = UiParts.icon(null, 0)
	_offline_icon.custom_minimum_size = Vector2(89, 45)
	_offline_icon.size_flags_horizontal = SIZE_SHRINK_CENTER
	_offline_header.add_child(_offline_icon)
	_offline_title = UiParts.wrapped("", 18)
	_offline_title.theme_type_variation = &"GildedHeading"
	_offline_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_offline_header.add_child(_offline_title)
	_offline_header.hide()
	_top = UiParts.row(stack, 8)
	UiParts.nebula_heading(_top)
	_top.minimum_size_changed.connect(_queue_layout)
	_icon = UiParts.icon(null, 42)
	_top.add_child(_icon)
	_heading = UiParts.wrapped("", 19)
	_heading.theme_type_variation = &"GildedHeading"
	_heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_top.add_child(_heading)
	_close = UiParts.button("×")
	_close.name = "CloseComparison"
	_close.theme_type_variation = &"CompactDismiss"
	_close.add_theme_font_size_override(&"font_size", 15)
	_close.pressed.connect(func() -> void: dismissed.emit())
	_top.add_child(_close)
	_close.hide()
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = SIZE_EXPAND_FILL
	_scroll.scroll_deadzone = 8
	stack.add_child(_scroll)
	_copy = UiParts.stack(_scroll, 9)
	_copy.size_flags_horizontal = SIZE_EXPAND_FILL
	_copy.minimum_size_changed.connect(_queue_layout)
	_intro = UiParts.wrapped("", 14, true)
	_copy.add_child(_intro)
	_intro.hide()
	_table = ComparisonTable.new()
	_table.name = "ComparisonTable"
	_copy.add_child(_table)
	_table.hide()
	_body = UiParts.wrapped("", 14)
	_copy.add_child(_body)
	_reward_row = UiParts.row(_copy, 5)
	_reward_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_reward_row.add_child(UiParts.icon(preload("res://assets/ui/concept/essence.png"), 25))
	_reward_value = UiParts.label("", 16)
	_reward_value.size_flags_horizontal = SIZE_SHRINK_CENTER
	_reward_value.add_theme_color_override(&"font_color", Color("#abff29"))
	_reward_row.add_child(_reward_value)
	_reward_row.hide()


func _build_actions(stack: VBoxContainer) -> void:
	_actions = UiParts.row(stack)
	_cancel = UiParts.button("")
	_cancel.theme_type_variation = &"RuneDetailAction"
	_cancel.size_flags_horizontal = SIZE_EXPAND_FILL
	_cancel.pressed.connect(func() -> void: dismissed.emit())
	_actions.add_child(_cancel)
	_confirm = UiParts.button("")
	_confirm.size_flags_horizontal = SIZE_EXPAND_FILL
	_confirm.theme_type_variation = &"RuneAscendAction"
	_confirm.pressed.connect(func() -> void: confirmed.emit())
	_actions.add_child(_confirm)


func set_insets(insets: Vector4) -> void:
	_insets = insets
	_layout()


func show_details(title: String, body: String, icon: Texture2D, allow_confirm: bool, mode: Mode = Mode.CONFIRMATION) -> void:
	_comparison = false
	_close.hide()
	_intro.hide()
	_table.hide()
	_heading.text = title
	_body.text = body
	_icon.texture = icon
	var report := mode != Mode.CONFIRMATION
	_compact_report = mode == Mode.OFFLINE
	_apply_report_style()
	_offline_icon.texture = icon
	_offline_title.text = title
	_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if _compact_report else HORIZONTAL_ALIGNMENT_LEFT
	_cancel.text = tr("action.close" if report else "action.cancel")
	_confirm.text = tr("action.confirm")
	_confirm.visible = not report
	_confirm.disabled = not allow_confirm
	_layout()
	if not visible:
		_scroll.scroll_vertical = 0
		show()
		_cancel.grab_focus()
	elif report and not _cancel.has_focus():
		_cancel.grab_focus()


func show_offline(duration: String, gain: String) -> void:
	_reward_value.text = "+" + gain
	_reward_value.accessibility_name = "%s · %s" % [tr("currency.essence"), _reward_value.text]
	show_details(tr("offline.title"), duration, preload("res://assets/ui/concept/offline.png"), false, Mode.OFFLINE)


func show_comparison(quote: Dictionary, error: String, busy: bool) -> void:
	_comparison = true
	_compact_report = false
	_apply_report_style()
	_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_heading.text = quote.title
	_icon.texture = quote.icon
	_intro.text = quote.intro
	_intro.visible = not _intro.text.is_empty()
	_table.display(quote.rows)
	_table.show()
	_body.text = quote.body if error.is_empty() else quote.body + "\n" + error
	_close.accessibility_name = tr("action.close")
	_close.show()
	_cancel.text = tr("action.close" if quote.action == "action.upgrade" else "action.cancel")
	_confirm.text = tr(quote.action)
	_confirm.show()
	_confirm.disabled = not quote.ready or busy
	_layout()
	if not visible:
		_scroll.scroll_vertical = 0
		show()
		_cancel.grab_focus()
	elif _confirm.disabled and _confirm.has_focus():
		_cancel.grab_focus()


func _apply_report_style() -> void:
	_top.visible = not _compact_report
	_offline_header.visible = _compact_report
	_reward_row.visible = _compact_report
	_actions.alignment = BoxContainer.ALIGNMENT_CENTER if _compact_report else BoxContainer.ALIGNMENT_BEGIN
	_cancel.size_flags_horizontal = SIZE_SHRINK_CENTER if _compact_report else SIZE_EXPAND_FILL
	_cancel.custom_minimum_size.x = 145.0 if _compact_report else 48.0


func _queue_layout() -> void:
	if _comparison:
		_layout.call_deferred()


func _dismiss_outside(event: InputEvent) -> void:
	if _comparison and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT \
			and not event.pressed:
		dismissed.emit()


func _layout() -> void:
	var start := Vector2(_insets.x, _insets.y) + Vector2(12, 12)
	var end := size - Vector2(_insets.z, _insets.w) - Vector2(12, 12)
	var available := (end - start).max(Vector2.ZERO)
	var width := minf(available.x, 380.0)
	var height := 330.0
	if _comparison:
		height = PADDING * 2 + GAP * 2 + _top.get_combined_minimum_size().y \
			+ _cancel.get_combined_minimum_size().y + _copy.get_combined_minimum_size().y + 2.0
	elif _compact_report:
		height = _report_height(width)
	_panel.size = Vector2(width, minf(available.y, height))
	_panel.position = start + (available - _panel.size) * 0.5


func _report_height(width: float) -> float:
	var body_width := width - PADDING * 2
	var heading_height := _offline_icon.custom_minimum_size.y + _text_height(_offline_title, body_width)
	return PADDING * 2 + GAP * 2 + heading_height + _text_height(_body, body_width) \
		+ _reward_row.get_combined_minimum_size().y + 9.0 + _cancel.get_combined_minimum_size().y + 4.0


func _text_height(label: Label, width: float) -> float:
	var font := label.get_theme_font(&"font")
	return font.get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT,
		maxf(width, 1.0), label.get_theme_font_size(&"font_size")).y
