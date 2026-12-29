class_name StatPopover
extends Control

const KEYS := ["stat.multiplier", "stat.exponent", "stat.speed"]
const ACCENTS := [Color("#b59af6"), Color("#eec980"), Color("#84d8f7")]
const ICONS := [
	preload("res://assets/ui/concept/multiplier.png"),
	preload("res://assets/ui/concept/exponent.png"),
	preload("res://assets/ui/concept/speed.png"),
]

var _index := -1
var _wallet_index := -1
var _wallet_key := ""
var _wallet_rows: WalletInfoRows
var _anchor: Button
var _panel: Panel
var _scroll: ScrollContainer
var _icon: TextureRect
var _name: Label
var _value: Label
var _description: Label
var _example: Label
var _source: Label
var _formula: Label
var _close: Button
var _insets := Vector4.ZERO
var _quit_on_back := true


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	_panel = Panel.new()
	add_child(_panel)
	UiParts.trim_gem(_panel)
	var margins := MarginContainer.new()
	for side: StringName in [&"margin_left", &"margin_top", &"margin_right", &"margin_bottom"]:
		margins.add_theme_constant_override(side, 10)
	_panel.add_child(margins)
	margins.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var stack := UiParts.stack(margins, 3)
	_build_heading(stack)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = SIZE_EXPAND_FILL
	stack.add_child(_scroll)
	var copy := UiParts.stack(_scroll, 5)
	copy.size_flags_horizontal = SIZE_EXPAND_FILL
	_description = UiParts.wrapped("", 14)
	_example = UiParts.wrapped("", 13)
	_source = UiParts.wrapped("", 12, true)
	_formula = UiParts.wrapped("", 12, true)
	for label: Label in [_description, _example, _source, _formula]:
		copy.add_child(label)
	_wallet_rows = WalletInfoRows.new()
	_wallet_rows.dismissed.connect(dismiss.bind(true))
	copy.add_child(_wallet_rows)
	_wallet_rows.hide()
	resized.connect(_layout)
	hide()


func _build_heading(stack: VBoxContainer) -> void:
	var row := UiParts.row(stack, 8)
	UiParts.nebula_heading(row)
	_icon = UiParts.icon(null, 38)
	_icon.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(_icon)
	var text := UiParts.stack(row, 0)
	text.size_flags_horizontal = SIZE_EXPAND_FILL
	text.size_flags_vertical = SIZE_SHRINK_CENTER
	_name = UiParts.label("", 18)
	_name.theme_type_variation = &"GildedHeading"
	_value = UiParts.label("", 15)
	text.add_child(_name)
	text.add_child(_value)
	_close = UiParts.button("×")
	_close.theme_type_variation = &"CompactDismiss"
	_close.accessibility_name = tr("action.close")
	_close.pressed.connect(dismiss.bind(true))
	row.add_child(_close)


func open(index: int, anchor: Button, values: Array[String]) -> void:
	if _anchor == anchor and visible:
		dismiss(false)
		return
	_index = index
	_wallet_index = -1
	_wallet_rows.hide()
	_description.show()
	_prepare(anchor, ICONS[index], ACCENTS[index])
	for label: Label in [_value, _example, _source, _formula]:
		label.show()
	refresh(values)
	_reveal()


func open_effect(anchor: Button, title: String, effect: String, color: Color) -> void:
	if _anchor == anchor and visible:
		dismiss(false)
		return
	_index = -1
	_wallet_index = -1
	_wallet_rows.hide()
	_description.show()
	_prepare(anchor, RuneOrbitPairs.ICON, color.lightened(0.43))
	_name.text = title
	_description.text = effect
	for label: Label in [_value, _example, _source, _formula]:
		label.hide()
	_layout()
	_reveal()


func open_wallet(index: int, anchor: Button, currency: Dictionary) -> void:
	if _anchor == anchor and visible:
		dismiss(false)
		return
	_index = -1
	_wallet_index = index
	_wallet_key = currency.key
	_prepare(anchor, currency.icon, currency.accent)
	for label: Label in [_value, _example, _source, _formula]:
		label.hide()
	_wallet_rows.show()
	_description.hide()
	refresh_wallet(currency.values, currency.details)
	_reveal()


func refresh_wallet(values: Array[String], details: Array[String]) -> void:
	if _wallet_index < 0:
		return
	var key := _wallet_key
	_name.text = tr(key)
	_description.text = tr(key + "_help")
	_wallet_rows.refresh(_wallet_index, values[_wallet_index], details[_wallet_index], _description.text)
	_layout()


func _prepare(anchor: Button, icon: Texture2D, color: Color) -> void:
	if _anchor == null:
		_quit_on_back = get_tree().is_quit_on_go_back()
		get_tree().set_quit_on_go_back(false)
	_anchor = anchor
	var frame := get_theme_stylebox(&"panel", &"RuneDetailPanel").duplicate() as StyleBoxTexture
	frame.modulate_color = Color(0.92, 0.84, 1.0)
	_panel.add_theme_stylebox_override(&"panel", frame)
	_icon.material = null
	_icon.texture = icon
	_name.add_theme_color_override(&"font_color", color)
	_example.add_theme_color_override(&"font_color", color)
	_close.accessibility_name = tr("action.close")


func _reveal() -> void:
	_scroll.scroll_vertical = 0
	show()
	_close.grab_focus()


func refresh(values: Array[String]) -> void:
	if _index < 0:
		return
	var key: String = KEYS[_index]
	_name.text = tr(key)
	_value.text = ["×", "^", ""][_index] + values[_index]
	_description.text = tr(key + "_help")
	_example.text = tr(key + "_example")
	_source.text = tr(key + "_source")
	_formula.text = tr("stat.income_formula")
	_close.accessibility_name = tr("action.close")
	_layout()


func set_insets(insets: Vector4) -> void:
	_insets = insets
	_layout()


func dismiss(restore_focus: bool) -> void:
	if _anchor == null:
		return
	var prior := _anchor
	_anchor = null
	_index = -1
	_wallet_index = -1
	hide()
	get_tree().set_quit_on_go_back(_quit_on_back)
	if restore_focus and is_instance_valid(prior) and prior.is_visible_in_tree():
		prior.grab_focus()


func _layout() -> void:
	if _anchor == null:
		return
	var anchor := _anchor.get_global_rect()
	var left := _insets.x + 8.0
	var right := size.x - _insets.z - 8.0
	var top := anchor.end.y - global_position.y - 4.0
	var bottom := size.y - _insets.w - 8.0
	var width := minf(right - left, 344.0)
	var x := clampf(anchor.get_center().x - global_position.x - width * 0.5, left, right - width)
	_panel.position = Vector2(x, top)
	_panel.size = Vector2(width, minf(_content_height(width - 24.0), bottom - top))


func _content_height(width: float) -> float:
	var height := 77.0 if _index < 0 else 90.0
	if _wallet_index >= 0:
		height += _wallet_rows.preferred_height(width) + 10.0
	for label: Label in [_description, _example, _source, _formula]:
		if not label.visible:
			continue
		height += label.get_theme_font(&"font").get_multiline_string_size(label.text,
			HORIZONTAL_ALIGNMENT_LEFT, maxf(width, 1.0), label.get_theme_font_size(&"font_size")).y
	return height


func _input(event: InputEvent) -> void:
	if _anchor == null:
		return
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		dismiss(true)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not _panel.get_global_rect().has_point(event.position) and not _anchor.get_global_rect().has_point(event.position):
			dismiss(false)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and _anchor != null:
		# Keep the OS quit flag disabled until this notification finishes.
		var restore := _quit_on_back
		dismiss(true)
		get_tree().set_quit_on_go_back(false)
		_restore_back.call_deferred(restore)


func _restore_back(restore: bool) -> void:
	if _anchor == null:
		get_tree().set_quit_on_go_back(restore)


func _exit_tree() -> void:
	if _anchor != null:
		get_tree().set_quit_on_go_back(_quit_on_back)
