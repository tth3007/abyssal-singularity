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
	_bonus = _label(self, 15)
	_bonus.add_theme_color_override(&"font_color", get_theme_color(&"success", &"ShellTokens"))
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
			frame.add_child(UiParts.diamond_rule())
		var row := UiParts.row(frame, 3)
		row.custom_minimum_size.y = 30
		for column: int in range(3):
			var cell := _label(row, 12)
			cell.size_flags_horizontal = SIZE_EXPAND_FILL
			cell.clip_text = true
			cell.resized.connect(func() -> void: UiParts.fit_text(cell, cell.text, 12))
		_rows.append(row)
	_close = UiParts.button("")
	_close.theme_type_variation = &"CompactAction"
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
		_set_row(_rows[index + 1], [UiParts.localized_number(row.threshold), "+%d%%" % roundi(row.bonus * 100),
			tr("mastery.state." + row.status)], row.status == "reached")
	_close.text = tr("action.close")


func _set_row(row: HBoxContainer, text: Array, reached := false) -> void:
	for column: int in text.size():
		var cell := row.get_child(column) as Label
		UiParts.fit_text(cell, text[column], 12)
		if reached:
			cell.add_theme_color_override(&"font_color", get_theme_color(&"success", &"ShellTokens"))
		else:
			cell.remove_theme_color_override(&"font_color")


func _label(parent: Container, font_size: int) -> Label:
	var label := UiParts.wrapped("", font_size)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	parent.add_child(label)
	return label
