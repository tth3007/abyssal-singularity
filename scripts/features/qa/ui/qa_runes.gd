extends VBoxContainer

var _entries: Array[Dictionary]
var _slots: Array[Button] = []
var _speeds: Array[Button] = []
var _selected := 0
var _request: Callable
var _state: Dictionary
var level: LineEdit
var rank: LineEdit


func build(entries: Array[Dictionary], request: Callable) -> void:
	_entries = entries
	_request = request
	add_theme_constant_override(&"separation", 2)
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override(&"h_separation", 2)
	grid.add_theme_constant_override(&"v_separation", 2)
	add_child(grid)
	for index: int in entries.size():
		var slot := action(grid, "", _select.bind(index), entries[index].id)
		slot.toggle_mode = true
		slot.custom_minimum_size = Vector2(44, 44)
		var portrait := RunePortrait.new()
		slot.add_child(portrait)
		portrait.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		portrait.texture = entries[index].icon
		_slots.append(slot)
	add_child(UiParts.diamond_rule())
	level = input_box(_row("gm.level", preload("res://assets/ui/icons/rune_detail_level.png")), "gm.level", "100")
	rank = input_box(_row("layer.ascension", preload("res://assets/ui/icons/ascension.png")), "layer.ascension", "2")
	var apply := UiParts.row(self)
	action(apply, "gm.apply", _apply.bind(false), "Apply")
	action(apply, "gm.all", _apply.bind(true), "ApplyAll")
	add_child(UiParts.diamond_rule())
	var offline := _row("gm.offline", preload("res://assets/ui/icons/offline_reward.svg"))
	for i: int in 3:
		var value: String = ["300", "3600", "28800"][i]
		action(offline, ["gm.minutes", "gm.hour", "gm.hours"][i],
			request.bind("offline", value), "Offline" + value)
	var speeds := _row("gm.speed", preload("res://assets/ui/icons/stat_speed.png"))
	for value: String in ["1", "10", "100"]:
		var button := action(speeds, "x" + value, request.bind("speed", value), "Speed" + value)
		button.toggle_mode = true
		_speeds.append(button)


func _row(key: String, texture: Texture2D) -> HBoxContainer:
	var row := UiParts.row(self, 3)
	row.custom_minimum_size.y = 44
	row.add_child(UiParts.icon(texture, 18))
	var caption := UiParts.wrapped(key, 12)
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(caption)
	return row


static func input_box(row: Container, key: String, hint: String) -> LineEdit:
	var field := LineEdit.new()
	field.placeholder_text = hint
	field.accessibility_name = TranslationServer.translate(key)
	field.theme_type_variation = &"CompactEdit"
	field.custom_minimum_size = Vector2(82, 44)
	field.size_flags_vertical = SIZE_SHRINK_CENTER
	field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	field.add_theme_constant_override(&"minimum_character_width", 3)
	field.add_theme_font_size_override(&"font_size", 14)
	row.add_child(field)
	return field


static func action(row: Container, key: String, callback: Callable, tag: String) -> Button:
	var button := UiParts.button(key)
	button.name = tag
	button.theme_type_variation = &"ShopPrice"
	button.custom_minimum_size = Vector2(48, 44)
	button.size_flags_horizontal = SIZE_EXPAND_FILL
	button.size_flags_vertical = SIZE_SHRINK_CENTER
	button.add_theme_font_size_override(&"font_size", 12)
	button.pressed.connect(callback)
	row.add_child(button)
	return button


func refresh(view: Dictionary, speed: int) -> void:
	_state = view.runes
	_select(_selected)
	for index: int in _speeds.size():
		var active: bool = speed == [1, 10, 100][index]
		_speeds[index].set_pressed_no_signal(active)
		_speeds[index].theme_type_variation = &"ShopPrice" if active else &"OrbitEffectChip"


func _select(index: int) -> void:
	_selected = index
	var rune: Dictionary = _state[_entries[index].id]
	level.text = str(rune.level)
	rank.text = str(rune.ascension)
	for i: int in _slots.size():
		var slot := _slots[i]
		slot.set_pressed_no_signal(i == index)
		slot.accessibility_name = UiParts.rune_name(_entries[i])
		slot.tooltip_text = slot.accessibility_name
		var tile := StyleBoxFlat.new()
		tile.bg_color = Color("#20152c")
		if i == index:
			tile.border_color = Color("#ffda44")
			tile.set_border_width_all(2)
		for style: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed"]:
			slot.add_theme_stylebox_override(style, tile)


func _apply(all: bool) -> void:
	_request.call("rune", level.text.strip_edges(), "all" if all else _entries[_selected].id,
		rank.text.strip_edges())
