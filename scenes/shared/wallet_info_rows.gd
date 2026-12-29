class_name WalletInfoRows
extends VBoxContainer

signal dismissed

var values: Array[Label] = []
var close: Button
var _labels: Array[Label] = []
var _explanation: Label


func _ready() -> void:
	add_theme_constant_override(&"separation", 5)
	var values_frame := PanelContainer.new()
	values_frame.theme_type_variation = &"ShortRunePanel"
	add_child(values_frame)
	var data := UiParts.stack(values_frame, 3)
	for index: int in 2:
		var row := UiParts.row(data)
		var name_label := UiParts.wrapped("", 13, true)
		var value := UiParts.wrapped("", 14)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(name_label)
		row.add_child(value)
		_labels.append(name_label)
		values.append(value)
	_explanation = UiParts.wrapped("", 14)
	_explanation.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_explanation)
	close = UiParts.button("")
	close.theme_type_variation = &"RuneDetailAction"
	close.size_flags_horizontal = SIZE_SHRINK_CENTER
	close.custom_minimum_size.x = 130
	close.pressed.connect(dismissed.emit)
	add_child(close)


func refresh(index: int, balance: String, detail: String, explanation: String) -> void:
	_labels[0].text = tr("detail.balance")
	_labels[1].text = tr("stat.income" if index == 0 else "detail.rebirth_reward")
	values[0].text = balance
	values[1].text = tr("header.income_format") % detail if index == 0 else detail
	values[1].add_theme_color_override(&"font_color", Color("#a6fb52") if index == 0 else Color("#e9dff6"))
	_explanation.text = explanation
	close.text = tr("action.close")


func preferred_height(width: float) -> float:
	var height := close.get_combined_minimum_size().y + 21.0
	for index: int in _labels.size():
		height += maxf(_text_height(_labels[index], width * 0.52),
			_text_height(values[index], width * 0.44))
	return height + _text_height(_explanation, width)


func _text_height(label: Label, width: float) -> float:
	var font := label.get_theme_font(&"font")
	return font.get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT,
		maxf(width, 1.0), label.get_theme_font_size(&"font_size")).y
