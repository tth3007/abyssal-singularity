class_name ResetSummary
extends VBoxContainer
## UI-only explanation of the approved reset matrix. Never changes game state.

const ESSENCE := preload("res://assets/ui/concept/essence.png")
const RUNES := preload("res://assets/ui/concept/compass.png")
const ASCEND := preload("res://assets/ui/icons/rune_detail_ascension.png")
const REBIRTH := preload("res://assets/ui/icons/rebirth.png")
const SHARD := preload("res://assets/ui/concept/soul_stones.png")
const HALL := preload("res://assets/ui/icons/nav_soul_hall.png")
const FORMATION := preload("res://assets/ui/icons/nav_array.png")
const MATTER := preload("res://assets/ui/icons/mvp2/dark_matter.png")
const SINGULARITY := preload("res://assets/ui/icons/mvp2/singularity.png")
const PURIFICATION := preload("res://assets/ui/icons/mvp2/purification/purification.png")
const ENERGY := preload("res://assets/ui/icons/mvp2/purification/energy.png")
const TALENT := preload("res://assets/ui/icons/mvp2/transcendence.png")
const MASTERY := preload("res://assets/ui/icons/mvp2/mastery_laurel_100.png")
const SETTINGS := preload("res://assets/ui/icons/nav_settings_fantasy.png")

const RESET_COLOR := Color("#f0a9b2")
const KEEP_COLOR := Color("#a5f68a")

var reset_title: Label
var keep_title: Label
var reset_buttons: Array[Button] = []
var keep_buttons: Array[Button] = []
var detail: Label
var _reset_row: HBoxContainer
var _keep_row: HBoxContainer
var _mode := ""
var _locale := ""
var _selected: Button


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_PASS
	add_theme_constant_override(&"separation", 1)
	_reset_row = UiParts.row(self, 2)
	reset_title = _heading(_reset_row, RESET_COLOR)
	add_child(UiParts.thin_rule())
	_keep_row = UiParts.row(self, 2)
	keep_title = _heading(_keep_row, KEEP_COLOR)
	detail = UiParts.wrapped("", 12)
	detail.hide()
	add_child(detail)
	visibility_changed.connect(func() -> void:
		if not is_visible_in_tree():
			_clear_detail()
	)


func refresh(mode: String) -> void:
	var locale := TranslationServer.get_locale()
	if mode == _mode and locale == _locale:
		return
	_mode = mode
	_locale = locale
	_clear_detail()
	_clear_row(_reset_row, reset_title)
	_clear_row(_keep_row, keep_title)
	reset_buttons.clear()
	keep_buttons.clear()
	reset_title.text = tr("reset.summary.reset")
	keep_title.text = tr("reset.summary.keep")
	if mode == "convergence":
		_text(_reset_row, "reset.summary.none")
		_text(_keep_row, "reset.summary.all")
		return
	_add(_reset_row, reset_buttons, "essence", [ESSENCE])
	_add(_reset_row, reset_buttons, "runes", [RUNES, ASCEND])
	if mode == "breakthrough":
		_add(_reset_row, reset_buttons, "cycle_hall", [REBIRTH, SHARD])
		_add(_reset_row, reset_buttons, "awakening_reset", [HALL, FORMATION])
		_add(_keep_row, keep_buttons, "singularity", [SINGULARITY, MATTER])
		_add(_keep_row, keep_buttons, "purification", [PURIFICATION, ENERGY])
		_add(_keep_row, keep_buttons, "talent_mastery", [TALENT, MASTERY])
		_add(_keep_row, keep_buttons, "rights", [SETTINGS])
	else:
		_add(_keep_row, keep_buttons, "shards", [SHARD])
		_add(_keep_row, keep_buttons, "upgrades", [HALL, FORMATION])
		_add(_keep_row, keep_buttons, "mastery", [MASTERY])
		_add(_keep_row, keep_buttons, "talents", [TALENT])


func _heading(row: HBoxContainer, color: Color) -> Label:
	var title := UiParts.label("", 12)
	title.modulate = color
	title.custom_minimum_size.x = 47
	title.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(title)
	return title


func _text(row: HBoxContainer, key: String) -> void:
	var label := UiParts.wrapped(tr(key), 12)
	row.add_child(label)


func _clear_row(row: HBoxContainer, heading: Label) -> void:
	for child: Node in row.get_children():
		if child != heading:
			row.remove_child(child)
			child.queue_free()


func _add(row: HBoxContainer, buttons: Array[Button], id: String, art: Array) -> void:
	var key := "reset.summary." + id
	var button := Button.new()
	button.name = id
	button.flat = true
	button.toggle_mode = true
	button.custom_minimum_size = Vector2(44, 44)
	button.size_flags_horizontal = SIZE_SHRINK_BEGIN
	button.tooltip_text = tr(key)
	button.accessibility_name = tr(key)
	var center := CenterContainer.new()
	center.mouse_filter = MOUSE_FILTER_IGNORE
	button.add_child(center)
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var icons := UiParts.row(center, 0)
	icons.mouse_filter = MOUSE_FILTER_IGNORE
	for texture: Texture2D in art:
		icons.add_child(UiParts.icon(texture, 21 if art.size() > 1 else 29))
	button.pressed.connect(_show_detail.bind(button, key, row == _reset_row))
	row.add_child(button)
	buttons.append(button)


func _show_detail(button: Button, key: String, is_reset: bool) -> void:
	if _selected == button:
		_clear_detail()
		return
	_clear_detail()
	_selected = button
	button.set_pressed_no_signal(true)
	detail.modulate = RESET_COLOR if is_reset else KEEP_COLOR
	detail.text = "%s %s" % [reset_title.text if is_reset else keep_title.text, tr(key)]
	detail.show()


func _clear_detail() -> void:
	if is_instance_valid(_selected):
		_selected.set_pressed_no_signal(false)
	_selected = null
	if is_instance_valid(detail):
		detail.hide()
