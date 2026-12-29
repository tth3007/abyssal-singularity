class_name ResourceHeader
extends VBoxContainer

signal stat_requested(index: int)

const ESSENCE_ICON := preload("res://assets/ui/icons/essence.png")
const STONE_ICON := preload("res://assets/ui/icons/soul_shards.png")

var _essence: Label
var _shards: Label
var _essence_label: Label
var _stone_label: Label
var _income: Label
var _rebirth_reward: Label
var _stats: Array[Button] = []
var stat_values: Array[String] = []


func _ready() -> void:
	add_theme_constant_override(&"separation", 1)
	var wallets := UiParts.row(self, 6)
	var essence := _wallet(wallets, ESSENCE_ICON, &"EssenceWallet")
	var stones := _wallet(wallets, STONE_ICON, &"StoneWallet")
	_essence_label = _value(essence, 10, true)
	_stone_label = _value(stones, 10, true)
	_essence = _value(essence, 16)
	_shards = _value(stones, 16)
	_shards.add_theme_color_override(&"font_color", Color("#bdeafd"))
	_income = _value(essence, 10)
	_income.add_theme_color_override(&"font_color", Color("#a4dec2"))
	_rebirth_reward = _value(stones, 10, true)
	_build_stats()


func _build_stats() -> void:
	var row := UiParts.row(self, 4)
	for index: int in StatPopover.KEYS.size():
		var button := UiParts.button("")
		button.theme_type_variation = &"RuneBuyMode"
		button.icon = StatPopover.ICONS[index]
		button.add_theme_constant_override(&"icon_max_width", 21)
		button.add_theme_font_size_override(&"font_size", 13)
		button.add_theme_color_override(&"font_color", StatPopover.ACCENTS[index])
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		button.clip_text = true
		row.add_child(button)
		var frame := button.get_theme_stylebox(&"normal").duplicate() as StyleBoxTexture
		frame.modulate_color = StatPopover.ACCENTS[index]
		frame.expand_margin_top = -11.0
		frame.expand_margin_bottom = -11.0
		for state: StringName in [&"normal", &"hover", &"pressed"]:
			button.add_theme_stylebox_override(state, frame)
		button.pressed.connect(func() -> void: stat_requested.emit(index))
		_stats.append(button)


func refresh(view: Dictionary, quote: Dictionary) -> void:
	_essence_label.text = tr("currency.essence")
	_stone_label.text = tr("currency.soul_shards")
	UiParts.fit_text(_essence, UiParts.localized_number(view.economy.essence), 16)
	UiParts.fit_text(_shards, UiParts.localized_number(view.economy.soul_shards), 16)
	UiParts.fit_text(_income, tr("header.income_format") % UiParts.localized_number(view.stats.income), 10)
	var reward := tr("header.rebirth_unavailable")
	if quote.ok:
		reward = tr("header.rebirth_reward") % UiParts.localized_number(quote.reward)
		_rebirth_reward.add_theme_color_override(&"font_color", Color("#a4dec2"))
	else:
		_rebirth_reward.remove_theme_color_override(&"font_color")
	UiParts.fit_text(_rebirth_reward, reward, 10)
	stat_values = [
		UiParts.localized_number(view.stats.multiplier),
		UiParts.localized_decimal(String.num(view.stats.exponent, 4)),
		UiParts.localized_decimal(String.num(view.stats.speed, 3)) + "/s",
	]
	for index: int in _stats.size():
		var button := _stats[index]
		button.text = stat_values[index]
		button.accessibility_name = "%s · %s" % [tr(StatPopover.KEYS[index]), button.text]
		button.tooltip_text = button.accessibility_name


func _wallet(parent: HBoxContainer, icon: Texture2D, style: StringName) -> VBoxContainer:
	var chip := PanelContainer.new()
	chip.theme_type_variation = style
	chip.size_flags_horizontal = SIZE_EXPAND_FILL
	parent.add_child(chip)
	var row := UiParts.row(chip, 6)
	var image := UiParts.icon(icon, 30)
	image.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(image)
	var values := UiParts.stack(row, 0)
	values.size_flags_horizontal = SIZE_EXPAND_FILL
	values.size_flags_vertical = SIZE_SHRINK_CENTER
	return values


func _value(parent: Container, font_size: int, muted: bool = false) -> Label:
	var label := UiParts.label("", font_size, muted)
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	parent.add_child(label)
	label.resized.connect(func() -> void: UiParts.fit_text(label, label.text, font_size))
	return label
