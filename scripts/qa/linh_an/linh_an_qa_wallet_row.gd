class_name LinhAnQaWalletRow
extends HBoxContainer

signal submit_requested(id: String, text: String)

var resource_id := ""
var _title: Label
var _value: Label
var _input: LineEdit
var _apply: Button
var _unlocked := false


func _init() -> void:
	add_theme_constant_override("separation", 5)
	mouse_filter = Control.MOUSE_FILTER_PASS
	custom_minimum_size.y = 50


func setup(id: String, display_name: String, full_name: String, texture: Texture2D) -> void:
	resource_id = id
	var icon := TextureRect.new()
	icon.texture = texture
	icon.custom_minimum_size = Vector2(26, 26)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(icon)
	var labels := VBoxContainer.new()
	labels.add_theme_constant_override("separation", 0)
	labels.custom_minimum_size.x = 76
	labels.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(labels)
	_title = Label.new()
	_title.text = display_name
	_title.tooltip_text = full_name
	_title.accessibility_name = full_name
	_title.clip_text = true
	_title.add_theme_font_size_override("font_size", 12)
	labels.add_child(_title)
	_value = Label.new()
	_value.clip_text = true
	_value.add_theme_font_size_override("font_size", 10)
	labels.add_child(_value)

	_input = LineEdit.new()
	_input.custom_minimum_size = Vector2(65, 44)
	_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_input.add_theme_font_size_override("font_size", 13)
	_input.accessibility_name = "Nhập " + full_name
	_input.placeholder_text = ""
	_input.text_changed.connect(func(_text: String) -> void: _update_button())
	add_child(_input)
	_apply = Button.new()
	_apply.text = "Đặt"
	_apply.theme_type_variation = &"RuneDetailAction"
	_apply.custom_minimum_size = Vector2(47, 44)
	_apply.add_theme_font_size_override("font_size", 12)
	_apply.mouse_filter = Control.MOUSE_FILTER_PASS
	_apply.accessibility_name = "Đặt " + full_name
	_apply.pressed.connect(func() -> void:
		if not _apply.disabled:
			submit_requested.emit(resource_id, _input.text)
	)
	add_child(_apply)
	_update_button()


func refresh(balance: BigDecimal, unlocked: bool) -> void:
	_unlocked = unlocked
	var text := balance.serialize() if balance != null else "0"
	_value.text = text if unlocked else "Chưa mở"
	_value.tooltip_text = text if unlocked else "Chưa mở Ấn"
	_value.accessibility_name = _value.tooltip_text
	_input.editable = unlocked
	_update_button()


func clear_input() -> void:
	_input.clear()
	_update_button()


func _update_button() -> void:
	if _apply != null:
		_apply.disabled = not _unlocked or _input.text.is_empty()
