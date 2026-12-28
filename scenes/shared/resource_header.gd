class_name ResourceHeader
extends VBoxContainer

const ESSENCE_ICON := preload("res://assets/ui/icons/essence.png")
const STONE_ICON := preload("res://assets/ui/icons/soul_shards.png")
const STAT_KEYS := ["stat.multiplier", "stat.exponent", "stat.speed"]

var _essence: Label
var _shards: Label
var _essence_label: Label
var _stone_label: Label
var _income: Label
var _stats: Array[Label] = []


func _ready() -> void:
	add_theme_constant_override(&"separation", 3)
	var wallets := UiParts.row(self, 6)
	var essence := _wallet(wallets, ESSENCE_ICON, &"EssenceWallet", 1.35)
	var stones := _wallet(wallets, STONE_ICON, &"StoneWallet", 1.0)
	_essence_label = UiParts.label("", 10, true)
	_stone_label = UiParts.label("", 10, true)
	essence.add_child(_essence_label)
	stones.add_child(_stone_label)
	_essence = _value(essence, 16)
	_shards = _value(stones, 16)
	_shards.add_theme_color_override(&"font_color", Color("#bdeafd"))
	_income = _value(essence, 10)
	_income.add_theme_color_override(&"font_color", Color("#a4dec2"))
	var stats := PanelContainer.new()
	stats.theme_type_variation = &"HeaderStats"
	add_child(stats)
	var row := UiParts.row(stats, 4)
	for index: int in STAT_KEYS.size():
		if index > 0:
			row.add_child(VSeparator.new())
		var label := _value(row, 11)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.size_flags_horizontal = SIZE_EXPAND_FILL
		_stats.append(label)


func refresh(view: Dictionary) -> void:
	_essence_label.text = tr("currency.essence")
	_stone_label.text = tr("currency.soul_shards")
	UiParts.fit_text(_essence, UiParts.number(view.economy.essence), 16)
	UiParts.fit_text(_shards, UiParts.number(view.economy.soul_shards), 16)
	UiParts.fit_text(_income, tr("header.income_format") % UiParts.number(view.stats.income), 10)
	var values := [
		"×" + UiParts.number(view.stats.multiplier), String.num(view.stats.exponent, 4),
		String.num(view.stats.speed, 3),
	]
	for index: int in _stats.size():
		UiParts.fit_text(_stats[index], "%s  %s" % [tr(STAT_KEYS[index]), values[index]], 11)


func _wallet(parent: HBoxContainer, icon: Texture2D, style: StringName, ratio: float) -> VBoxContainer:
	var chip := PanelContainer.new()
	chip.theme_type_variation = style
	chip.size_flags_horizontal = SIZE_EXPAND_FILL
	chip.size_flags_stretch_ratio = ratio
	parent.add_child(chip)
	var row := UiParts.row(chip, 6)
	var image := UiParts.icon(icon, 30)
	image.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(image)
	var values := UiParts.stack(row, 0)
	values.size_flags_horizontal = SIZE_EXPAND_FILL
	values.size_flags_vertical = SIZE_SHRINK_CENTER
	return values


func _value(parent: Container, font_size: int) -> Label:
	var label := UiParts.label("", font_size)
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	parent.add_child(label)
	label.resized.connect(func() -> void: UiParts.fit_text(label, label.text, font_size))
	return label
