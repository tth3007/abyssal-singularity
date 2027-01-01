class_name ResetSummary
extends VBoxContainer
## Read-only, reusable two-column reset matrix. No gameplay mutation.

const ESSENCE := preload("res://assets/ui/concept/essence.png")
const ASCEND := preload("res://assets/ui/icons/rune_detail_ascension.png")
const REBIRTH := preload("res://assets/ui/icons/rebirth.png")
const SHARD := preload("res://assets/ui/concept/soul_stones.png")
const HALL := preload("res://assets/ui/icons/nav_soul_hall.png")
const SINGULARITY := preload("res://assets/ui/icons/mvp2/singularity.png")
const PURIFICATION := preload("res://assets/ui/icons/mvp2/purification/purification.png")
const TALENT := preload("res://assets/ui/icons/mvp2/transcendence.png")
const MASTERY := preload("res://assets/ui/icons/mvp2/mastery_laurel_100.png")
const PHANTOM := preload("res://assets/ui/icons/mvp2/purification/phantom.png")
const SETTINGS := preload("res://assets/ui/icons/nav_settings_fantasy.png")
const RESET_ICON := preload("res://assets/ui/icons/reset_summary_reset.svg")
const KEEP_ICON := preload("res://assets/ui/icons/reset_summary_keep.svg")

const RESET_COLOR := Color("#f0a9b2")
const KEEP_COLOR := Color("#a5f68a")
const ROW_HEIGHT := 17

var reset_title: Label
var keep_title: Label
var reset_column: Button
var keep_column: Button
var reset_rows: VBoxContainer
var keep_rows: VBoxContainer
var reset_labels: Dictionary = {}
var keep_labels: Dictionary = {}
var detail: Label
var _columns: HBoxContainer
var _mode := ""
var _locale := ""
var _lost: Array[String] = []
var _selected: Button


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_PASS
	add_theme_constant_override(&"separation", 3)
	_columns = UiParts.row(self, 5)
	reset_column = _column()
	reset_rows = _stack(reset_column)
	reset_title = _heading(reset_rows, RESET_COLOR, RESET_ICON)
	var divider := UiParts.thin_rule()
	divider.custom_minimum_size = Vector2(1, 0)
	_columns.add_child(divider)
	keep_column = _column()
	keep_rows = _stack(keep_column)
	keep_title = _heading(keep_rows, KEEP_COLOR, KEEP_ICON)
	detail = UiParts.wrapped("", 12)
	detail.hide()
	add_child(detail)
	reset_column.pressed.connect(_show_detail.bind(reset_column, RESET_COLOR))
	keep_column.pressed.connect(_show_detail.bind(keep_column, KEEP_COLOR))
	visibility_changed.connect(func() -> void:
		if not is_visible_in_tree():
			_clear_detail()
	)


func refresh(mode: String, lost: Array[String] = []) -> void:
	var locale := TranslationServer.get_locale()
	if mode == _mode and locale == _locale and lost == _lost:
		return
	_mode = mode
	_locale = locale
	_lost = lost.duplicate()
	_clear_detail()
	_clear_rows(reset_rows)
	_clear_rows(keep_rows)
	reset_labels.clear()
	keep_labels.clear()
	reset_title.text = tr("reset.summary.reset_title")
	keep_title.text = tr("reset.summary.keep_title")
	var reset_details := PackedStringArray()
	var keep_details := PackedStringArray()
	if mode == "convergence":
		if lost.is_empty():
			_add(reset_rows, reset_labels, reset_details, "none", RESET_ICON)
		_add(keep_rows, keep_labels, keep_details, "all" if lost.is_empty() else "remaining", KEEP_ICON)
	else:
		_add(reset_rows, reset_labels, reset_details, "essence", ESSENCE)
		_add(reset_rows, reset_labels, reset_details, "runes", ASCEND, "runes_short")
		if mode == "breakthrough":
			_add(reset_rows, reset_labels, reset_details, "cycle_hall", REBIRTH, "cycle_short")
			_add(reset_rows, reset_labels, reset_details, "awakening_reset", HALL, "hall_short")
			_add(keep_rows, keep_labels, keep_details, "singularity", SINGULARITY, "singularity_short")
			_add(keep_rows, keep_labels, keep_details, "purification", PURIFICATION, "purification_short")
			_add(keep_rows, keep_labels, keep_details, "dark_hall", HALL)
			_add(keep_rows, keep_labels, keep_details, "phantoms", PHANTOM)
			_add(keep_rows, keep_labels, keep_details, "talent_remaining", TALENT)
			_add(keep_rows, keep_labels, keep_details, "mastery", MASTERY)
			_add(keep_rows, keep_labels, keep_details, "rights", SETTINGS, "rights_short")
		else:
			_add(keep_rows, keep_labels, keep_details, "shards", SHARD)
			_add(keep_rows, keep_labels, keep_details, "upgrades", HALL, "upgrades_short")
			_add(keep_rows, keep_labels, keep_details, "mastery", MASTERY)
			_add(keep_rows, keep_labels, keep_details, "talents", TALENT)
	# The quote identifies exactly which purchased nodes are returned. No UI inference.
	for id: String in lost:
		var name_key := "talent.node." + id
		var name_text := tr(name_key)
		_add_row(reset_rows, reset_labels, "lost_" + id, TALENT, name_text, RESET_COLOR)
		reset_details.append(tr("reset.summary.talent_lost") % name_text)
	_finish_column(reset_column, reset_rows, reset_title.text, reset_details)
	_finish_column(keep_column, keep_rows, keep_title.text, keep_details)


func _column() -> Button:
	var button := Button.new()
	button.flat = true
	button.toggle_mode = true
	button.size_flags_horizontal = SIZE_EXPAND_FILL
	button.size_flags_stretch_ratio = 1
	button.custom_minimum_size = Vector2(0, 44)
	_columns.add_child(button)
	return button


func _stack(button: Button) -> VBoxContainer:
	var stack := VBoxContainer.new()
	stack.mouse_filter = MOUSE_FILTER_IGNORE
	stack.add_theme_constant_override(&"separation", 0)
	button.add_child(stack)
	stack.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	return stack


func _heading(stack: VBoxContainer, color: Color, texture: Texture2D) -> Label:
	var row := UiParts.row(stack, 3)
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.custom_minimum_size.y = 22
	row.add_child(UiParts.icon(texture, 19))
	var title := UiParts.label("", 13)
	title.modulate = color
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_child(title)
	return title


func _clear_rows(stack: VBoxContainer) -> void:
	for i: int in range(stack.get_child_count() - 1, 0, -1):
		var child := stack.get_child(i)
		stack.remove_child(child)
		child.queue_free()


func _add(stack: VBoxContainer, labels: Dictionary, descriptions: PackedStringArray, id: String,
		texture: Texture2D, short_id := "") -> void:
	var full := tr("reset.summary." + id)
	descriptions.append(full)
	_add_row(stack, labels, id, texture, full if short_id.is_empty() else tr("reset.summary." + short_id))


func _add_row(stack: VBoxContainer, labels: Dictionary, id: String, texture: Texture2D, caption: String,
		color := Color.WHITE) -> void:
	stack.add_child(UiParts.thin_rule())
	var row := UiParts.row(stack, 4)
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.custom_minimum_size.y = ROW_HEIGHT
	row.add_child(UiParts.icon(texture, 15))
	var label := UiParts.label(caption, 12)
	label.modulate = color
	label.clip_text = true
	label.size_flags_horizontal = SIZE_EXPAND_FILL
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.resized.connect(func() -> void: UiParts.fit_text(label, caption, 12))
	row.add_child(label)
	labels[id] = label


func _finish_column(button: Button, stack: VBoxContainer, title: String, descriptions: PackedStringArray) -> void:
	button.custom_minimum_size.y = maxf(44.0, stack.get_combined_minimum_size().y)
	button.tooltip_text = "%s\n%s" % [title, "\n".join(descriptions)]
	button.accessibility_name = button.tooltip_text


func _show_detail(button: Button, color: Color) -> void:
	if _selected == button:
		_clear_detail()
		return
	_clear_detail()
	_selected = button
	button.set_pressed_no_signal(true)
	detail.modulate = color
	detail.text = button.tooltip_text
	detail.show()


func _clear_detail() -> void:
	if is_instance_valid(_selected):
		_selected.set_pressed_no_signal(false)
	_selected = null
	if is_instance_valid(detail):
		detail.hide()
