class_name ResourceHeader
extends PanelContainer

var _essence_label: Label
var _essence: Label
var _income: Label
var _shards: Label
var _stats: Array[Label] = []


func _ready() -> void:
	theme_type_variation = &"CompactPanel"
	UiParts.art(self, preload("res://assets/ui/frames/resource_bar.png"), 0.17)
	var stack := UiParts.stack(self, 5)
	var wallet := UiParts.row(stack, 8)
	wallet.add_child(UiParts.icon(preload("res://assets/ui/icons/essence.png"), 40))
	var values := UiParts.stack(wallet, 0)
	values.size_flags_horizontal = SIZE_EXPAND_FILL
	_essence_label = UiParts.label("", 13, true)
	_essence = UiParts.label("", 25)
	_essence.theme_type_variation = &"ResourceValue"
	_essence.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_income = UiParts.wrapped("", 13)
	values.add_child(_essence_label)
	values.add_child(_essence)
	values.add_child(_income)
	var shards_row := UiParts.row(stack)
	shards_row.add_child(UiParts.icon(preload("res://assets/ui/icons/soul_shards.png"), 20))
	_shards = UiParts.wrapped("", 13, true)
	shards_row.add_child(_shards)
	var stats_row := UiParts.row(stack, 4)
	for stat: String in ["multiplier", "exponent", "speed"]:
		var chip := UiParts.wrapped("", 12)
		chip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		chip.accessibility_name = stat
		stats_row.add_child(chip)
		_stats.append(chip)


func refresh(view: Dictionary) -> void:
	_essence_label.text = tr("currency.essence")
	_essence.text = UiParts.number(view.economy.essence)
	_essence.add_theme_font_size_override(&"font_size", 18 if _essence.text.length() > 17 else 25)
	_income.text = tr("header.income_format") % UiParts.number(view.stats.income)
	_shards.text = tr("header.shards_format") % UiParts.number(view.economy.soul_shards)
	var values := [
		"×" + UiParts.number(view.stats.multiplier), String.num(view.stats.exponent, 4),
		String.num(view.stats.speed, 3),
	]
	var keys := ["stat.multiplier", "stat.exponent", "stat.speed"]
	for index: int in _stats.size():
		_stats[index].text = "%s\n%s" % [tr(keys[index]), values[index]]
		_stats[index].accessibility_name = _stats[index].text
