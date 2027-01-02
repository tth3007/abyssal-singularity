class_name WalletInfoRows
extends VBoxContainer

var values: Array[Label] = []
var _labels: Array[Label] = []
var _explanation: Label


func _ready() -> void:
	add_theme_constant_override(&"separation", 5)
	var data := UiParts.stack(self, 3)
	for index: int in 2:
		var row := UiParts.row(data)
		row.draw.connect(func() -> void:
			var y := row.size.y + 0.5
			row.draw_line(Vector2(0, y), Vector2(row.size.x, y), Color("#674b7d"))
		)
		var name_label := UiParts.wrapped("", 13, true)
		var value := UiParts.wrapped("", 14)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(name_label)
		row.add_child(value)
		_labels.append(name_label)
		values.append(value)
	_explanation = UiParts.wrapped("", 14)
	add_child(_explanation)


func refresh(index: int, balance: String, detail: String, explanation: String) -> void:
	_labels[0].text = tr("detail.balance")
	_labels[1].text = tr("detail.rebirth_reward" if index == 1 else "stat.income")
	values[0].text = balance
	if index == 3:
		values[1].text = tr("purification.rate_hour") % detail
	elif index == 0:
		values[1].text = tr("header.income_format") % detail
	else:
		values[1].text = tr("singularity.rate") % detail if index == 2 and detail != "—" else detail
	values[1].add_theme_color_override(&"font_color", Color("#a6fb52") if index != 1 else Color("#e9dff6"))
	_explanation.text = explanation


func preferred_height(width: float) -> float:
	var height := 13.0
	for index: int in _labels.size():
		height += maxf(_text_height(_labels[index], width * 0.52),
			_text_height(values[index], width * 0.44))
	return height + _text_height(_explanation, width)


func _text_height(label: Label, width: float) -> float:
	var font := label.get_theme_font(&"font")
	return font.get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT,
		maxf(width, 1.0), label.get_theme_font_size(&"font_size")).y
