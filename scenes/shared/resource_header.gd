class_name ResourceHeader
extends VBoxContainer

signal stat_requested(index: int)
signal wallet_requested(index: int)

const KEYS := ["currency.essence", "currency.soul_shards", "currency.dark_matter"]
const ICONS := [
	preload("res://assets/ui/concept/essence.png"),
	preload("res://assets/ui/concept/soul_stones.png"),
	preload("res://assets/ui/icons/mvp2/dark_matter.png"),
]
const ACCENTS := [Color("#eec980"), Color("#bdeafd"), Color("#c59aff")]
const AMOUNT_SIZE := 15
const SECONDARY_SIZE := 12

var wallets: Array[Button] = []
var _crystals: Array[TextureRect] = []
var _amounts: Array[Label] = []
var _secondary: Array[Label] = []
var _stats: Array[Button] = []
var _compact := false
var _reserved: Control
var _gold_reserved: Control
var stat_values: Array[String] = []
var full_stat_values: Array[String] = []
var wallet_values: Array[String] = []
var wallet_details: Array[String] = []
var _full_wallet_values: Array[String] = []
var _full_wallet_details: Array[String] = []


func _ready() -> void:
	add_theme_constant_override(&"separation", 2)
	var case := PanelContainer.new()
	case.theme_type_variation = &"HeaderEssenceFrame"
	add_child(case)
	var group := UiParts.stack(case, 0)
	_build_wallet(group, 0)
	var separator := HSeparator.new()
	separator.mouse_filter = MOUSE_FILTER_IGNORE
	group.add_child(separator)
	_build_stats(group)
	var stone_row := UiParts.row(self, 4)
	_build_wallet(stone_row, 1)
	_build_wallet(stone_row, 2)
	wallets[2].hide()
	_reserved = Control.new()
	_reserved.mouse_filter = MOUSE_FILTER_IGNORE
	_reserved.size_flags_horizontal = SIZE_EXPAND_FILL
	stone_row.add_child(_reserved)
	_gold_reserved = Control.new()
	_gold_reserved.mouse_filter = MOUSE_FILTER_IGNORE
	_gold_reserved.size_flags_horizontal = SIZE_EXPAND_FILL
	stone_row.add_child(_gold_reserved)


func _build_wallet(parent: Container, index: int) -> void:
	var button := UiParts.button("")
	button.theme_type_variation = &"StatRow" if index == 0 else &"ResourceWallet"
	button.name = ["EssenceWallet", "StoneWallet", "MatterWallet"][index]
	button.custom_minimum_size = Vector2(0, 30)
	button.size_flags_horizontal = SIZE_EXPAND_FILL
	button.pressed.connect(wallet_requested.emit.bind(index))
	parent.add_child(button)
	wallets.append(button)
	var row := UiParts.row(button, 4)
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	row.offset_left = 6
	row.offset_right = -6
	var image := UiParts.icon(ICONS[index], 24 if index == 0 else 20)
	_crystals.append(image)
	image.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(image)
	var amount := _value(row, AMOUNT_SIZE, Color("#f3e8f5"))
	amount.size_flags_horizontal = SIZE_EXPAND_FILL
	amount.size_flags_vertical = SIZE_SHRINK_CENTER
	amount.mouse_filter = MOUSE_FILTER_IGNORE
	_amounts.append(amount)
	var secondary := _value(row, SECONDARY_SIZE, Color("#adf55b"))
	secondary.size_flags_horizontal = SIZE_EXPAND_FILL
	secondary.size_flags_stretch_ratio = 1.12 if index == 0 else 1.1
	secondary.size_flags_vertical = SIZE_SHRINK_CENTER
	secondary.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	secondary.mouse_filter = MOUSE_FILTER_IGNORE
	_secondary.append(secondary)


func _build_stats(parent: VBoxContainer) -> void:
	var rail := UiParts.row(parent, 0)
	for index: int in StatPopover.KEYS.size():
		var button := UiParts.button("")
		button.custom_minimum_size = Vector2(0, 26)
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		button.theme_type_variation = &"StatRow"
		if index > 0:
			var rule := VSeparator.new()
			rule.mouse_filter = MOUSE_FILTER_IGNORE
			rule.custom_minimum_size.y = 18
			rule.size_flags_vertical = SIZE_SHRINK_CENTER
			rail.add_child(rule)
		rail.add_child(button)
		button.icon = StatPopover.ICONS[index]
		button.alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.add_theme_constant_override(&"icon_max_width", 19)
		button.add_theme_font_size_override(&"font_size", 14)
		button.add_theme_color_override(&"font_color", Color("#f3e8f5"))
		button.clip_text = true
		button.pressed.connect(stat_requested.emit.bind(index))
		_stats.append(button)
		button.resized.connect(_fit_stat.bind(button))


func refresh(view: Dictionary, quote: Dictionary) -> void:
	var income := UiParts.compact_number(view.stats.income)
	var reward := UiParts.compact_number(quote.reward, true) if quote.ok else ""
	wallet_values = [UiParts.compact_number(view.economy.essence), UiParts.compact_number(view.economy.soul_shards, true)]
	wallet_details = [income, reward if quote.ok else "—"]
	_full_wallet_values = [UiParts.wallet_number(view.economy.essence), UiParts.wallet_number(view.economy.soul_shards)]
	_full_wallet_details = [UiParts.wallet_number(view.stats.income),
		UiParts.wallet_number(quote.reward) if quote.ok else "—"]
	var singularity: Dictionary = view.get("singularity", {})
	var matter := BigNumber.parse(str(singularity.get("dark_matter", "0")))
	var rate := BigNumber.parse(str(singularity.get("rate", 0.0)))
	var matter_visible: bool = singularity.get("count", 0) > 0
	var converged: bool = singularity.get("converged", false)
	wallets[2].visible = matter_visible
	_reserved.visible = not matter_visible
	wallet_values.append(UiParts.compact_number(matter.serialize(), true))
	wallet_details.append(UiParts.wallet_number(rate.serialize()) if converged else "—")
	_full_wallet_values.append(UiParts.wallet_number(matter.serialize()))
	_full_wallet_details.append(wallet_details[2])
	for index: int in wallets.size():
		wallets[index].accessibility_name = tr(KEYS[index]) + " · " + _full_wallet_values[index]
		wallets[index].accessibility_description = tr(KEYS[index] + "_help")
		wallets[index].tooltip_text = wallets[index].accessibility_name
		_amounts[index].text = wallet_values[index]
	_fit_amounts()
	UiParts.fit_text(_secondary[0], tr("header.income_format") % income, SECONDARY_SIZE)
	UiParts.fit_text(_secondary[1], "", SECONDARY_SIZE)
	# The narrow Soul Stone wallet shows its balance only; the quote remains in the wallet popup.
	_secondary[1].hide()
	UiParts.fit_text(_secondary[2], tr("singularity.rate") % wallet_details[2] if converged else "", 10)
	_secondary[2].visible = converged
	stat_values = [
		"×" + UiParts.compact_number(view.stats.multiplier),
		UiParts.localized_decimal(String.num(view.stats.exponent, 4)),
		tr("header.speed_format") % UiParts.localized_decimal(String.num(view.stats.speed, 3)),
	]
	full_stat_values = [
		UiParts.full_number(view.stats.multiplier),
		UiParts.localized_decimal(String.num(view.stats.exponent, 12)),
		tr("header.speed_format") % UiParts.localized_decimal(String.num(view.stats.speed, 12)),
	]
	for index: int in _stats.size():
		var button := _stats[index]
		button.text = stat_values[index]
		_fit_stat(button)
		button.accessibility_name = "%s · %s" % [tr(StatPopover.KEYS[index]), full_stat_values[index]]
		button.tooltip_text = button.accessibility_name


func _fit_stat(button: Button) -> void:
	var preferred := 11 if _compact else 12
	var limit := button.size.x - button.get_theme_stylebox(&"normal").get_minimum_size().x
	limit -= button.get_theme_constant(&"icon_max_width") + button.get_theme_constant(&"h_separation") + 2
	var width := button.get_theme_font(&"font").get_string_size(button.text,
		HORIZONTAL_ALIGNMENT_LEFT, -1, preferred).x
	var fitted := floori(preferred * limit / width) if width > 0.0 and limit > 0.0 else preferred
	button.add_theme_font_size_override(&"font_size", clampi(fitted, 9, preferred))


func _fit_amounts() -> void:
	var shared_size := 14 if _compact else AMOUNT_SIZE
	for label: Label in _amounts:
		if not label.is_visible_in_tree():
			continue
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
		wallet.custom_minimum_size.y = 26 if compact else 30
	for index: int in _crystals.size():
		_crystals[index].custom_minimum_size = Vector2.ONE * (20 if compact or index > 0 else 24)
	for button: Button in _stats:
		button.custom_minimum_size.y = 24 if compact else 26
		button.add_theme_constant_override(&"icon_max_width", 16 if compact else 19)
		_fit_stat(button)
