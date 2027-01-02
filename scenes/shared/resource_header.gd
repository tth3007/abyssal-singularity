class_name ResourceHeader
extends VBoxContainer

signal stat_requested(index: int)
signal wallet_requested(index: int)

const KEYS := ["currency.essence", "currency.soul_shards", "currency.dark_matter", "purification.energy"]
const ICONS := [
	preload("res://assets/ui/concept/essence.png"),
	preload("res://assets/ui/concept/soul_stones.png"),
	preload("res://assets/ui/icons/mvp2/dark_matter.png"),
	preload("res://assets/ui/icons/mvp2/purification/energy.png"),
]
const ACCENTS := [Color("#eec980"), Color("#bdeafd"), Color("#c59aff"), Color("#84d8f7")]
const AMOUNT_SIZE := 13
const SECONDARY_SIZE := 11

var wallets: Array[Button] = []
var _crystals: Array[TextureRect] = []
var _amounts: Array[Label] = []
var _secondary: Array[Label] = []
var _stats: Array[Button] = []
var _compact := false
var _split := false
var _essence_rail: HBoxContainer
var _energy_rule: VSeparator
var _essence_row: HBoxContainer
var _essence_stack: VBoxContainer
var _touch_targets: HeaderTouchTargets
var _converged := false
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
	_essence_rail = UiParts.row(group, 0)
	_build_wallet(_essence_rail, 0)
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
	_energy_rule = VSeparator.new()
	_energy_rule.mouse_filter = MOUSE_FILTER_IGNORE
	_energy_rule.custom_minimum_size.y = 30
	_energy_rule.size_flags_vertical = SIZE_SHRINK_CENTER
	_essence_rail.add_child(_energy_rule)
	_build_wallet(_essence_rail, 3)
	wallets[3].hide()
	_energy_rule.hide()
	_touch_targets = HeaderTouchTargets.new()
	add_child(_touch_targets)
	_touch_targets.configure(self, wallets + _stats)


func set_touch_guard(guard: Callable) -> void:
	_touch_targets.guard = guard


func _build_wallet(parent: Container, index: int) -> void:
	var button := UiParts.button("")
	button.theme_type_variation = &"StatRow" if index in [0, 3] else &"ResourceWallet"
	button.name = ["EssenceWallet", "StoneWallet", "MatterWallet", "EnergyWallet"][index]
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
	row.resized.connect(_fit_wallets.call_deferred)
	var image := UiParts.icon(ICONS[index], 24 if index in [0, 3] else 20)
	_crystals.append(image)
	image.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(image)
	var text_parent: Container = row
	if index in [0, 3]:
		var stack := UiParts.stack(row, 0)
		stack.mouse_filter = MOUSE_FILTER_IGNORE
		stack.size_flags_horizontal = SIZE_EXPAND_FILL
		stack.size_flags_vertical = SIZE_SHRINK_CENTER
		if index == 0:
			_essence_row = row
			_essence_stack = stack
			stack.hide()
		else:
			text_parent = stack
	var amount := _value(text_parent, AMOUNT_SIZE, Color("#f3e8f5"))
	amount.size_flags_horizontal = SIZE_EXPAND_FILL
	amount.size_flags_vertical = SIZE_SHRINK_CENTER
	amount.mouse_filter = MOUSE_FILTER_IGNORE
	_amounts.append(amount)
	var secondary := _value(text_parent, SECONDARY_SIZE, Color("#adf55b"))
	secondary.size_flags_horizontal = SIZE_EXPAND_FILL
	secondary.size_flags_stretch_ratio = 1.12 if index == 0 else 1.1
	secondary.size_flags_vertical = SIZE_SHRINK_CENTER
	secondary.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if index == 3 else HORIZONTAL_ALIGNMENT_RIGHT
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
		button.add_theme_font_size_override(&"font_size", SECONDARY_SIZE)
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
	var rate := BigNumber.from_factor(float(singularity.get("rate", 0.0)))
	var matter_visible: bool = singularity.get("count", 0) > 0
	var converged: bool = singularity.get("converged", false)
	wallets[2].visible = matter_visible
	_reserved.visible = not matter_visible
	_converged = converged
	_gold_reserved.visible = not converged
	wallet_values.append(UiParts.compact_number(matter.serialize(), true))
	wallet_details.append(UiParts.wallet_number(rate.serialize()) if converged else "—")
	_full_wallet_values.append(UiParts.wallet_number(matter.serialize()))
	_full_wallet_details.append(wallet_details[2])
	var energy: Dictionary = view.get("energy_wallet", {})
	var energy_visible := not energy.is_empty()
	_set_energy_visible(energy_visible)
	var energy_balance: Dictionary = energy.get("balance", BigNumber.new().serialize())
	var energy_rate: Dictionary = energy.get("rate", BigNumber.new().serialize())
	wallet_values.append(UiParts.compact_number(energy_balance))
	wallet_details.append(UiParts.hourly_number(energy_rate, true))
	_full_wallet_values.append(UiParts.wallet_number(energy_balance))
	_full_wallet_details.append(UiParts.hourly_number(energy_rate))
	UiParts.fit_text(_secondary[3], tr("purification.rate_hour") % wallet_details[3], SECONDARY_SIZE)
	for index: int in wallets.size():
		wallets[index].accessibility_name = tr(KEYS[index]) + " · " + _full_wallet_values[index]
		wallets[index].accessibility_description = tr("purification.help" if index == 3 else KEYS[index] + "_help")
		wallets[index].tooltip_text = wallets[index].accessibility_name
		_amounts[index].text = wallet_values[index]
	UiParts.fit_text(_secondary[0], tr("header.income_format") % income, SECONDARY_SIZE)
	UiParts.fit_text(_secondary[1], "", SECONDARY_SIZE)
	# The narrow Soul Stone wallet shows its balance only; the quote remains in the wallet popup.
	_secondary[1].hide()
	UiParts.fit_text(_secondary[2], tr("singularity.rate") % wallet_details[2] if converged else "", 10)
	if not converged:
		_secondary[2].hide()
	_fit_wallets.call_deferred()
	var exponent := UiParts.coefficient_number(view.stats.exponent, true)
	var speed := tr("header.speed_format") % UiParts.speed_number(view.stats.speed)
	stat_values = ["×" + UiParts.compact_number(view.stats.multiplier), exponent, speed]
	full_stat_values = [UiParts.wallet_number(view.stats.multiplier), exponent, speed]
	for index: int in _stats.size():
		var button := _stats[index]
		button.text = stat_values[index]
		_fit_stat(button)
		button.accessibility_name = "%s · %s" % [tr(StatPopover.KEYS[index]), full_stat_values[index]]
		button.tooltip_text = button.accessibility_name


func _set_energy_visible(enabled: bool) -> void:
	if enabled == _split:
		return
	_split = enabled
	_energy_rule.visible = enabled
	wallets[3].visible = enabled
	var target: Container = _essence_stack if enabled else _essence_row
	for label: Label in [_amounts[0], _secondary[0]]:
		label.reparent(target, false)
	_essence_stack.visible = enabled
	_secondary[0].horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if enabled else HORIZONTAL_ALIGNMENT_RIGHT
	wallets[0].custom_minimum_size.y = 44 if enabled else (26 if _compact else 30)
	wallets[3].custom_minimum_size.y = 44


func _fit_stat(button: Button) -> void:
	var preferred := 10 if _compact else 11
	var limit := button.size.x - button.get_theme_stylebox(&"normal").get_minimum_size().x
	limit -= button.get_theme_constant(&"icon_max_width") + button.get_theme_constant(&"h_separation") + 2
	var width := button.get_theme_font(&"font").get_string_size(button.text,
		HORIZONTAL_ALIGNMENT_LEFT, -1, preferred).x
	var fitted := floori(preferred * limit / width) if width > 0.0 and limit > 0.0 else preferred
	button.add_theme_font_size_override(&"font_size", clampi(fitted, 9, preferred))


func _fit_wallets() -> void:
	if _amounts.size() != 4:
		return
	var matter := _amounts[2]
	var rate := _secondary[2]
	var row := matter.get_parent() as HBoxContainer
	var room := row.size.x - _crystals[2].size.x - row.get_theme_constant(&"separation") * 2
	var amount_min := UiParts.text_width(matter, 9)
	var rate_min := UiParts.text_width(rate, 9)
	rate.visible = _converged and room >= amount_min + rate_min + 2
	if rate.visible:
		var rate_width := minf(UiParts.text_width(rate, 10), room - amount_min - 2)
		rate.custom_minimum_size.x = maxf(rate_min, rate_width)
		rate.size_flags_horizontal = SIZE_SHRINK_END
	else:
		rate.custom_minimum_size.x = 0
	# Balance sizes are independent; never shrink all wallets because one is long.
	_fit_amounts()
	if rate.visible:
		UiParts.fit_text(rate, rate.text, 10)


func _fit_amounts() -> void:
	for label: Label in _amounts:
		if label.is_visible_in_tree():
			UiParts.fit_text(label, label.text, 12 if _compact else AMOUNT_SIZE)


func _value(parent: Container, font_size: int, color: Color) -> Label:
	var label := UiParts.label("", font_size)
	label.add_theme_color_override(&"font_color", color)
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	parent.add_child(label)
	if font_size == AMOUNT_SIZE:
		label.resized.connect(_fit_amounts)
		label.resized.connect(_fit_wallets.call_deferred)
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
	for index: int in wallets.size():
		wallets[index].custom_minimum_size.y = 44 if _split and index in [0, 3] else (26 if compact else 30)
	for index: int in _crystals.size():
		_crystals[index].custom_minimum_size = Vector2.ONE * (20 if compact or index > 0 else 24)
	for button: Button in _stats:
		button.custom_minimum_size.y = 24 if compact else 26
		button.add_theme_constant_override(&"icon_max_width", 16 if compact else 19)
		_fit_stat(button)
