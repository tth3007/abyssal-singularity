class_name MasteryDetail
extends VBoxContainer

signal dismissed

var _bonus: Label
var _highest: Label
var _total: Label
var _progress: CosmicProgress
var _progress_text: Label
var _rows: Array[HBoxContainer] = []
var _close: Button


func _ready() -> void:
	add_theme_constant_override(&"separation", 4)
	_bonus = _label(self, 16)
	_bonus.add_theme_color_override(&"font_color", Color("#a5f68a"))
	_highest = _label(self, 13)
	_total = _label(self, 13)
	_progress = CosmicProgress.new()
	_progress.custom_minimum_size.y = 14
	_progress.max_value = 1.0
	add_child(_progress)
	_progress_text = _label(self, 12)
	var frame := UiParts.stack(UiParts.compact_inset(UiParts.page_frame(self)), 0)
	for index: int in range(4):
		if index > 0:
			frame.add_child(UiParts.thin_rule())
		var row := UiParts.row(frame, 3)
		row.custom_minimum_size.y = 30
		row.add_child(UiParts.icon(null, 25))
		for column: int in range(3):
			var cell := _label(row, 13)
			cell.size_flags_horizontal = SIZE_EXPAND_FILL
			cell.size_flags_vertical = SIZE_FILL
			cell.clip_text = true
			cell.resized.connect(_fit_cell.bind(cell))
		_rows.append(row)
	_close = UiParts.button("")
	_close.theme_type_variation = &"CompactAction"
	_close.custom_minimum_size = Vector2(148, 44)
	_close.size_flags_horizontal = SIZE_SHRINK_CENTER
	_close.pressed.connect(dismissed.emit)
	add_child(_close)


func refresh(view: Dictionary, tint: Color) -> void:
	_bonus.text = tr("mastery.current_bonus") % roundi(view.bonus * 100.0)
	_highest.text = tr("mastery.highest")
	var total := UiParts.localized_number(view.total)
	_total.text = tr("mastery.total") % total
	_progress.tint = tint
	_progress.display_fraction(view.fraction)
	_progress_text.text = tr("mastery.max") if view.next.is_empty() else "%s / %s" % [
		total, UiParts.localized_number(view.next)]
	_progress.accessibility_name = _progress_text.text
	_set_row(_rows[0], [tr("mastery.milestone"), tr("mastery.bonus"), tr("mastery.status")])
	for index: int in view.milestones.size():
		var row: Dictionary = view.milestones[index]
		var badge := _rows[index + 1].get_child(0) as TextureRect
		badge.texture = MasteryBadges.TEXTURES.get(row.id)
		_set_row(_rows[index + 1], [UiParts.localized_number(row.threshold), "+%d%%" % roundi(row.bonus * 100),
			tr("mastery.state." + row.status)], row.status)
	_close.text = tr("action.close")


func _set_row(row: HBoxContainer, text: Array, status := "") -> void:
	for column: int in text.size():
		var cell := row.get_child(column + 1) as Label
		UiParts.fit_text(cell, text[column], 13)
		cell.theme_type_variation = &"MutedLabel" if status == "locked" else &""
		match status:
			"reached": cell.add_theme_color_override(&"font_color", Color("#a5f68a"))
			"next": cell.add_theme_color_override(&"font_color", Color("#ffe1a0"))
			_: cell.remove_theme_color_override(&"font_color")


func _fit_cell(cell: Label) -> void:
	UiParts.fit_text(cell, cell.text, 13)


func _label(parent: Container, font_size: int) -> Label:
	var label := UiParts.label("", font_size)
	label.custom_minimum_size.y = label.get_theme_font(&"font").get_height(font_size)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	parent.add_child(label)
	return label
