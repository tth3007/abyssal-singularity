class_name ComparisonTable
extends VBoxContainer

const EMPTY_VALUE := "—"

var _rows: Array[Array] = []
var _locale := ""
var _bold: FontVariation


func _ready() -> void:
	add_theme_constant_override(&"separation", 1)
	size_flags_horizontal = SIZE_EXPAND_FILL
	_bold = FontVariation.new()
	_bold.base_font = get_theme_default_font()
	_bold.variation_embolden = 0.7


func display(rows: Array[Array]) -> void:
	var locale := TranslationServer.get_locale()
	if rows == _rows and locale == _locale:
		return
	_rows = rows
	_locale = locale
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()
	if rows.is_empty():
		return
	_add_row(["", tr("comparison.current"), tr("comparison.new"), 0], true)
	for row: Array in rows:
		_add_row(row)


static func row(key: String, before: Variant, after: Variant = null, suffix := "", prefix := "") -> Array:
	var direction := 0
	if before is BigNumber and after is BigNumber:
		direction = after.compare(before)
	elif (before is float and after is float) or (before is int and after is int):
		direction = 1 if after > before else (-1 if after < before else 0)
	return [
		String(TranslationServer.translate(key)), _value(before, suffix, prefix),
		_value(after, suffix, prefix), direction,
	]


static func _value(value: Variant, suffix: String, prefix: String) -> String:
	if value == null:
		return EMPTY_VALUE
	var formatted: String
	if value is BigNumber:
		formatted = UiParts.localized_number(value.serialize(), 4)
	elif value is float:
		formatted = UiParts.localized_decimal(String.num(value, 6).trim_suffix(".0"))
	else:
		formatted = str(value)
	return prefix + formatted + suffix


func _add_row(values: Array, header := false) -> void:
	var background := PanelContainer.new()
	background.theme_type_variation = &"ComparisonHeader" if header else &"ComparisonRow"
	add_child(background)
	var cells := UiParts.row(background, 4)
	_add_cell(cells, values[0], 0, header)
	_add_cell(cells, values[1], 1, header)
	_add_cell(cells, values[2], 2, header, values[3])


func _add_cell(cells: HBoxContainer, value: String, column: int, header: bool, direction := 0) -> void:
	var cell := UiParts.wrapped(value, 14, column == 0 and not header)
	cell.size_flags_stretch_ratio = 1.45 if column == 0 else 1.0
	cell.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if column > 0:
		cell.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cells.add_child(cell)
	if header or direction != 0:
		cell.add_theme_font_override(&"font", _bold)
	if direction != 0:
		var upward := direction > 0
		var token := &"increase" if upward else &"decrease"
		cell.text = ("%s %s" % ["↑" if upward else "↓", value])
		cell.add_theme_color_override(&"font_color", get_theme_color(token, &"ComparisonTokens"))
		cell.accessibility_name = tr("comparison.increase" if upward else "comparison.decrease") % value
