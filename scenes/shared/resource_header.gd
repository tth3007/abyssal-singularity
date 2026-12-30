class_name ResourceHeader
extends VBoxContainer

signal stat_requested(index: int)
signal wallet_requested(index: int)

const KEYS := ["currency.essence", "currency.soul_shards"]
const ICONS := [
	preload("res://assets/ui/concept/essence.png"),
	preload("res://assets/ui/concept/soul_stones.png"),
]
const ACCENTS := [Color("#eec980"), Color("#bdeafd")]
const AMOUNT_SIZE := 18
const SECONDARY_SIZE := 11

var wallets: Array[Button] = []
var _crystals: Array[TextureRect] = []
var _amounts: Array[Label] = []
var _secondary: Array[Label] = []
var _stats: Array[Button] = []
var _compact := false
var stat_values: Array[String] = []
var full_stat_values: Array[String] = []
var wallet_values: Array[String] = []
var wallet_details: Array[String] = []
var _full_wallet_values: Array[String] = []
var _full_wallet_details: Array[String] = []


func _ready() -> void:
	add_theme_constant_override(&"separation", 1)
	var wallets_row := UiParts.row(self, 4)
	for index: int in KEYS.size():
		_build_wallet(wallets_row, index)
	_build_stats()


func _build_wallet(parent: HBoxContainer, index: int) -> void:
	var button := UiParts.button("")
	button.theme_type_variation = &"ResourceWallet"
	button.name = "EssenceWallet" if index == 0 else "StoneWallet"
	button.size_flags_horizontal = SIZE_EXPAND_FILL
	button.pressed.connect(wallet_requested.emit.bind(index))
	parent.add_child(button)
	wallets.append(button)
	var row := UiParts.row(button, 4)
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	row.offset_left = 9
	row.offset_right = -9
	var image := UiParts.icon(ICONS[index], 43)
	_crystals.append(image)
	image.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(image)
	var values := UiParts.stack(row, 0)
	values.mouse_filter = MOUSE_FILTER_IGNORE
	values.size_flags_horizontal = SIZE_EXPAND_FILL
	values.size_flags_vertical = SIZE_SHRINK_CENTER
	_amounts.append(_value(values, AMOUNT_SIZE, Color("#f3e8f5")))
	var secondary := _value(values, SECONDARY_SIZE, Color("#adf55b"))
	secondary.custom_minimum_size.y = ceilf(secondary.get_theme_font(&"font").get_height(SECONDARY_SIZE))
	_secondary.append(secondary)
	UiParts.trim_gem(button)


func _build_stats() -> void:
	var case := PanelContainer.new()
	case.theme_type_variation = &"StatCase"
	case.size_flags_horizontal = SIZE_EXPAND_FILL
	add_child(case)
	var rail := UiParts.row(case, 0)
	for index: int in StatPopover.KEYS.size():
		var button := UiParts.button("")
		button.custom_minimum_size = Vector2(44, 44)
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		button.theme_type_variation = &"StatRow"
		if index > 0:
			var rule := VSeparator.new()
			rule.mouse_filter = MOUSE_FILTER_IGNORE
			rule.custom_minimum_size.y = 22
			rule.size_flags_vertical = SIZE_SHRINK_CENTER
			rail.add_child(rule)
		rail.add_child(button)
		button.icon = StatPopover.ICONS[index]
		button.alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.add_theme_constant_override(&"icon_max_width", 23)
		button.add_theme_font_size_override(&"font_size", 14)
		button.add_theme_color_override(&"font_color", Color("#f3e8f5"))
		button.clip_text = true
		button.pressed.connect(stat_requested.emit.bind(index))
		_stats.append(button)
		button.resized.connect(_fit_stat.bind(button))
	var ornament := Control.new()
	ornament.mouse_filter = MOUSE_FILTER_IGNORE
	case.add_child(ornament)
	UiParts.trim_gem(ornament, 4)


func refresh(view: Dictionary, quote: Dictionary) -> void:
	var income := UiParts.compact_number(view.stats.income)
	var reward := UiParts.compact_number(quote.reward) if quote.ok else ""
	wallet_values = [UiParts.compact_number(view.economy.essence), UiParts.compact_number(view.economy.soul_shards)]
	wallet_details = [income, reward if quote.ok else "—"]
	_full_wallet_values = [UiParts.full_number(view.economy.essence), UiParts.full_number(view.economy.soul_shards)]
	_full_wallet_details = [UiParts.full_number(view.stats.income),
		UiParts.full_number(quote.reward) if quote.ok else "—"]
	for index: int in wallets.size():
		wallets[index].accessibility_name = tr(KEYS[index]) + " · " + _full_wallet_values[index]
		wallets[index].accessibility_description = tr(KEYS[index] + "_help")
		wallets[index].tooltip_text = wallets[index].accessibility_name
		_amounts[index].text = wallet_values[index]
	_fit_amounts()
	UiParts.fit_text(_secondary[0], tr("header.income_format") % income, SECONDARY_SIZE)
	UiParts.fit_text(_secondary[1], tr("header.rebirth_reward") % reward if quote.ok else "", SECONDARY_SIZE)
	stat_values = [
		UiParts.compact_number(view.stats.multiplier),
		UiParts.localized_decimal(String.num(view.stats.exponent, 4)),
		UiParts.localized_decimal(String.num(view.stats.speed, 3)) + "/s",
	]
	full_stat_values = [
		UiParts.full_number(view.stats.multiplier),
		UiParts.localized_decimal(String.num(view.stats.exponent, 12)),
		UiParts.localized_decimal(String.num(view.stats.speed, 12)) + "/s",
	]
	for index: int in _stats.size():
		var button := _stats[index]
		button.text = stat_values[index]
		_fit_stat(button)
		button.accessibility_name = "%s · %s" % [tr(StatPopover.KEYS[index]), full_stat_values[index]]
		button.tooltip_text = button.accessibility_name


func _fit_stat(button: Button) -> void:
	var preferred := 12 if _compact else 13
	var limit := button.size.x - button.get_theme_stylebox(&"normal").get_minimum_size().x
	limit -= button.get_theme_constant(&"icon_max_width") + button.get_theme_constant(&"h_separation") + 2
	var width := button.get_theme_font(&"font").get_string_size(button.text,
		HORIZONTAL_ALIGNMENT_LEFT, -1, preferred).x
	var fitted := floori(preferred * limit / width) if width > 0.0 and limit > 0.0 else preferred
	button.add_theme_font_size_override(&"font_size", clampi(fitted, 9, preferred))


func _fit_amounts() -> void:
	var shared_size := 17 if _compact else AMOUNT_SIZE
	for label: Label in _amounts:
		var width := label.get_theme_font(&"font").get_string_size(label.text,
			HORIZONTAL_ALIGNMENT_LEFT, -1, AMOUNT_SIZE).x
		if width > 0.0 and label.size.x > 0.0:
			shared_size = mini(shared_size, maxi(9, floori(AMOUNT_SIZE * label.size.x / width)))
	for label: Label in _amounts:
		label.add_theme_font_size_override(&"font_size", shared_size)


func _value(parent: Container, font_size: int, color: Color) -> Label:
	var label := UiParts.label("", font_size)
	label.add_theme_color_override(&"font_color", color)
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	parent.add_child(label)
	if font_size == AMOUNT_SIZE:
		label.resized.connect(_fit_amounts)
	else:
		label.resized.connect(func() -> void: UiParts.fit_text(label, label.text, font_size))
	return label


func open_wallet(index: int, popover: StatPopover) -> void:
	popover.open_wallet(index, wallets[index], {
		"key": KEYS[index], "icon": ICONS[index], "accent": ACCENTS[index],
		"values": _full_wallet_values, "details": _full_wallet_details,
	})


func set_compact(compact: bool) -> void:
	_compact = compact
	for wallet: Button in wallets:
		wallet.custom_minimum_size.y = 44 if compact else 48
	for crystal: TextureRect in _crystals:
		crystal.custom_minimum_size = Vector2.ONE * (35 if compact else 43)
	for button: Button in _stats:
		button.add_theme_constant_override(&"icon_max_width", 20 if compact else 24)
		_fit_stat(button)
