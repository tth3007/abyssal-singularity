class_name WalletInfoRows
extends VBoxContainer

signal dismissed

var values: Array[Label] = []
var close: Button
var _labels: Array[Label] = []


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
	close = UiParts.button("")
	close.theme_type_variation = &"RuneDetailAction"
	close.size_flags_horizontal = SIZE_SHRINK_CENTER
	close.custom_minimum_size.x = 130
	close.pressed.connect(dismissed.emit)
	add_child(close)


func refresh(index: int, balance: String, detail: String) -> void:
	_labels[0].text = tr("detail.balance")
	_labels[1].text = tr("stat.income_per_second" if index == 0 else "detail.rebirth_reward")
	values[0].text = balance
	values[1].text = detail
	close.text = tr("action.close")
