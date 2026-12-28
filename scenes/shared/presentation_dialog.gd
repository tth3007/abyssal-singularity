class_name PresentationDialog
extends Control

signal confirmed
signal dismissed

var _heading: Label
var _icon: TextureRect
var _body: Label
var _cancel: Button
var _confirm: Button
var _panel: Panel
var _scroll: ScrollContainer
var _insets := Vector4.ZERO


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.016, 0.04, 0.78)
	add_child(shade)
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_panel = Panel.new()
	_panel.add_theme_stylebox_override(&"panel", get_theme_stylebox(&"panel", &"PanelContainer"))
	add_child(_panel)
	var margins := MarginContainer.new()
	for side: StringName in [&"margin_left", &"margin_top", &"margin_right", &"margin_bottom"]:
		margins.add_theme_constant_override(side, 16)
	_panel.add_child(margins)
	margins.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var stack := UiParts.stack(margins, 10)
	var top := UiParts.row(stack, 8)
	_icon = UiParts.icon(null, 42)
	top.add_child(_icon)
	_heading = UiParts.wrapped("", 19)
	_heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top.add_child(_heading)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = SIZE_EXPAND_FILL
	_scroll.scroll_deadzone = 8
	stack.add_child(_scroll)
	_body = UiParts.wrapped("", 14)
	_scroll.add_child(_body)
	var buttons := UiParts.row(stack)
	_cancel = UiParts.button("")
	_cancel.size_flags_horizontal = SIZE_EXPAND_FILL
	_cancel.pressed.connect(func() -> void: dismissed.emit())
	buttons.add_child(_cancel)
	_confirm = UiParts.button("")
	_confirm.size_flags_horizontal = SIZE_EXPAND_FILL
	_confirm.theme_type_variation = &"GoldAction"
	_confirm.pressed.connect(func() -> void: confirmed.emit())
	buttons.add_child(_confirm)
	resized.connect(_layout)
	_layout()
	hide()


func set_insets(insets: Vector4) -> void:
	_insets = insets
	_layout()


func show_details(title: String, body: String, icon: Texture2D, allow_confirm: bool, report: bool) -> void:
	_heading.text = title
	_body.text = body
	_icon.texture = icon
	_cancel.text = tr("action.close" if report else "action.cancel")
	_confirm.text = tr("action.confirm")
	_confirm.visible = not report
	_confirm.disabled = not allow_confirm
	if not visible:
		_scroll.scroll_vertical = 0
		_layout()
		show()
		_cancel.grab_focus()
	elif report and not _cancel.has_focus():
		_cancel.grab_focus()


func _layout() -> void:
	var start := Vector2(_insets.x, _insets.y) + Vector2(12, 12)
	var end := size - Vector2(_insets.z, _insets.w) - Vector2(12, 12)
	var available := (end - start).max(Vector2.ZERO)
	_panel.size = available.min(Vector2(380, 330))
	_panel.position = start + (available - _panel.size) * 0.5
