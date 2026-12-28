class_name PresentationDialog
extends Control

signal confirmed
signal dismissed

var _heading: Label
var _icon: TextureRect
var _body: Label
var _cancel: Button
var _confirm: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.016, 0.04, 0.91)
	add_child(shade)
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	center.add_child(scroll)
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = SIZE_EXPAND_FILL
	scroll.add_child(panel)
	UiParts.art(panel, preload("res://assets/ui/frames/dialog.png"), 0.32)
	var stack := UiParts.stack(panel, 10)
	var top := UiParts.row(stack, 8)
	_icon = UiParts.icon(null, 42)
	top.add_child(_icon)
	_heading = UiParts.wrapped("", 19)
	_heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top.add_child(_heading)
	_body = UiParts.wrapped("", 14)
	stack.add_child(_body)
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
	resized.connect(func() -> void: scroll.custom_minimum_size = Vector2(minf(size.x - 24, 380), minf(size.y - 24, 370)))
	hide()


func show_details(title: String, body: String, icon: Texture2D, allow_confirm: bool, report: bool) -> void:
	_heading.text = title
	_body.text = body
	_icon.texture = icon
	_cancel.text = tr("action.close" if report else "action.cancel")
	_confirm.text = tr("action.confirm")
	_confirm.visible = not report
	_confirm.disabled = not allow_confirm
	if not visible:
		show()
		_cancel.grab_focus()
