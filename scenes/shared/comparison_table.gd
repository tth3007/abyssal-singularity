class_name ComparisonTable
extends VBoxContainer

const EMPTY_VALUE := "—"
const CELL_HEIGHT := 22.0

var _rows: Array[Array] = []
var _locale := ""
var _bold: FontVariation
var _cells: Array[Array] = []
var column_gap := 4
var caption_ratio := 1.35
# Optional icon-only captions; other comparison panels retain their text labels.
var caption_icons: Array[Texture2D] = []
var wrap_long_cells := false
var new_heading_key := "comparison.new"
var _row_notes: Dictionary[int, String] = {}


func _ready() -> void:
	add_theme_constant_override(&"separation", 1)
	size_flags_horizontal = SIZE_EXPAND_FILL
	_bold = FontVariation.new()
	_bold.base_font = get_theme_default_font()
	_bold.variation_embolden = 0.7


func display(rows: Array[Array], divider_after := 0, row_notes: Dictionary[int, String] = {}) -> void:
	var locale := TranslationServer.get_locale()
	if rows == _rows and row_notes == _row_notes and locale == _locale:
		return
	_rows = rows
	_locale = locale
	_row_notes = row_notes.duplicate()
	if _cells.size() != rows.size() + 1:
		_build_rows(rows.size(), divider_after)
	_update_row(_cells[0], ["", tr("comparison.current"), tr(new_heading_key), 0], true)
	for index: int in rows.size():
		_update_row(_cells[index + 1], rows[index], false, index)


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
		var container := UiParts.row(background, column_gap)
		for column: int in 3:
			var label := UiParts.label("", 14, column == 0 and index > 0)
			label.clip_text = true
			label.custom_minimum_size.y = CELL_HEIGHT
			label.size_flags_horizontal = SIZE_EXPAND_FILL
			label.size_flags_stretch_ratio = caption_ratio if column == 0 else 1.0
			label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			if column > 0:
				label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			container.add_child(label)
			var row_index := index - 1
			if column == 0 and row_index >= 0 and row_index < caption_icons.size() and caption_icons[row_index] != null:
				var art := UiParts.icon(caption_icons[row_index], 20)
				label.add_child(art)
				art.set_anchors_preset(Control.PRESET_CENTER)
				art.offset_left = -10.0
				art.offset_top = -10.0
				art.offset_right = 10.0
				art.offset_bottom = 10.0
				label.self_modulate.a = 0.0
			label.resized.connect(func() -> void: _fit_cell(label, row_index if column == 0 else -1))
			row_cells.append(label)
		_cells.append(row_cells)


func _fit_cell(label: Label, row_index: int) -> void:
	var name := label.accessibility_name
	UiParts.fit_text(label, label.text, 14)
	if wrap_long_cells and label.size.x > 0:
		var font_size := label.get_theme_font_size(&"font_size")
		while font_size > 10 and UiParts.text_width(label, font_size) > label.size.x:
			font_size -= 1
		label.add_theme_font_size_override(&"font_size", font_size)
		var needs_wrap := UiParts.text_width(label, font_size) > label.size.x
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if needs_wrap else TextServer.AUTOWRAP_OFF
		label.clip_text = not needs_wrap
	if row_index >= 0:
		var note: String = _row_notes.get(row_index, "")
		label.tooltip_text = " · ".join([label.text, note]) if not note.is_empty() else label.text
		label.accessibility_description = note
		label.mouse_filter = MOUSE_FILTER_PASS if not note.is_empty() or label.get_child_count() > 0 else MOUSE_FILTER_IGNORE
	elif not name.is_empty():
		label.accessibility_name = name


func _update_row(cells: Array, values: Array, header: bool, row_index := -1) -> void:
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
			label.text = value
			label.accessibility_name = value
			_fit_cell(label, row_index if column == 0 else -1)
		else:
			var upward := direction > 0
			var adverse: bool = values.size() > 4 and values[4]
			var token := &"increase" if upward != adverse else &"decrease"
			label.add_theme_color_override(&"font_color", get_theme_color(token, &"ComparisonTokens"))
			label.text = "%s %s" % ["↑" if upward else "↓", value]
			label.accessibility_name = tr("comparison.increase" if upward else "comparison.decrease") % value
			_fit_cell(label, -1)


static func row(key: String, before: Variant, after: Variant = null, suffix := "", prefix := "", adverse := false) -> Array:
	var direction := 0
	if before is BigNumber and after is BigNumber:
		direction = after.compare(before)
	elif (before is float and after is float) or (before is int and after is int):
		direction = 1 if after > before else (-1 if after < before else 0)
	var result := [
		String(TranslationServer.translate(key)), _value(before, suffix, prefix, key == "comparison.speed_per_second", key == "talent.exponent", 2 if key == "talent.factor" else 1),
		_value(after, suffix, prefix, key == "comparison.speed_per_second", key == "talent.exponent", 2 if key == "talent.factor" else 1), direction,
	]
	if adverse:
		result.append(true)
	return result


static func _value(value: Variant, suffix: String, prefix: String, rate: bool, precise: bool, decimals: int) -> String:
	if value == null:
		return EMPTY_VALUE
	var formatted: String
	if value is BigNumber:
		formatted = UiParts.wallet_number(value.serialize())
	elif value is float:
		formatted = UiParts.speed_number(value) if rate else UiParts.coefficient_number(value, precise, decimals)
	else:
		formatted = str(value)
	return prefix + formatted + suffix
