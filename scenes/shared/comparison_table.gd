class_name ComparisonTable
extends VBoxContainer

const EMPTY_VALUE := "—"
const CELL_HEIGHT := 22.0

var _rows: Array[Array] = []
var _locale := ""
var _bold: FontVariation
var _cells: Array[Array] = []


func _ready() -> void:
	add_theme_constant_override(&"separation", 1)
	size_flags_horizontal = SIZE_EXPAND_FILL
	_bold = FontVariation.new()
	_bold.base_font = get_theme_default_font()
	_bold.variation_embolden = 0.7


func display(rows: Array[Array], divider_after := 0) -> void:
	var locale := TranslationServer.get_locale()
	if rows == _rows and locale == _locale:
		return
	_rows = rows
	_locale = locale
	if _cells.size() != rows.size() + 1:
		_build_rows(rows.size(), divider_after)
	_update_row(_cells[0], ["", tr("comparison.current"), tr("comparison.new"), 0], true)
	for index: int in rows.size():
		_update_row(_cells[index + 1], rows[index], false)


func _build_rows(count: int, divider_after: int) -> void:
	_cells.clear()
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()
	for index: int in count + 1:
		var background := PanelContainer.new()
		background.theme_type_variation = &"ComparisonHeader" if index == 0 else &"ComparisonRow"
		if divider_after > 0 and index == divider_after + 1:
			add_child(UiParts.diamond_rule())
		add_child(background)
		var row_cells: Array[Label] = []
		var container := UiParts.row(background, 4)
		for column: int in 3:
			var label := UiParts.label("", 14, column == 0 and index > 0)
			label.clip_text = true
			label.custom_minimum_size.y = CELL_HEIGHT
			label.size_flags_horizontal = SIZE_EXPAND_FILL
			label.size_flags_stretch_ratio = 1.35 if column == 0 else 1.0
			label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			if column > 0:
				label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			container.add_child(label)
			label.resized.connect(func() -> void: UiParts.fit_text(label, label.text, 14))
			row_cells.append(label)
		_cells.append(row_cells)


func _update_row(cells: Array, values: Array, header: bool) -> void:
	for column: int in cells.size():
		var label: Label = cells[column]
		var direction: int = values[3] if column == 2 else 0
		var value: String = values[column]
		if header or direction != 0:
			label.add_theme_font_override(&"font", _bold)
		else:
			label.remove_theme_font_override(&"font")
		if direction == 0:
			label.remove_theme_color_override(&"font_color")
			UiParts.fit_text(label, value, 14)
		else:
			var upward := direction > 0
			var token := &"increase" if upward else &"decrease"
			label.add_theme_color_override(&"font_color", get_theme_color(token, &"ComparisonTokens"))
			UiParts.fit_text(label, "%s %s" % ["↑" if upward else "↓", value], 14)
			label.accessibility_name = tr("comparison.increase" if upward else "comparison.decrease") % value


static func content_height(row_count: int, grouped: bool) -> float:
	# Include the current/new header, one-pixel panel margins and the group divider.
	return (CELL_HEIGHT + 3.0) * (row_count + 1) - 1.0 + (8.0 if grouped else 0.0)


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
