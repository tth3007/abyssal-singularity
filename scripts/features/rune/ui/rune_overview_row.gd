class_name RuneOverviewRow
extends HBoxContainer
## Stable column proportions shared by the header and the scrolling Rune list.

signal detail_requested
signal action_requested(id: String, kind: String)

const RATIOS := [1.45, 0.92, 0.58, 1.02, 1.20]
const ESSENCE := preload("res://assets/ui/concept/essence.png")
const RATE := preload("res://assets/ui/concept/speed.png")
const HEADER_ICONS := [null, preload("res://assets/ui/icons/rune_detail_level.png"),
	preload("res://assets/ui/icons/rune_detail_ascension.png"), RATE, null]
const HEADER_KEYS := ["orbit.title", "stat.level", "layer.ascension", "stat.income_per_second", "action.upgrade"]
const ROW_HEIGHT := 44.0

var entry: Dictionary
var detail: Button
var action: Button
var _kind := ""
var _price_value: Dictionary = {}
var _income_value: Dictionary = {}
var _name: Label
var _labels: Array[Label] = []
var _seal: SealOverlay
var _portrait: TextureRect
var _laurel: TextureRect
var _amber: StyleBoxTexture
var cycle_remainder: Callable
var _cycle_unlocked := false
var _cycle_fraction := 0.0
var _phase := 0.0
var _period := INF
var _committed_remaining := -1.0
var _rate := 0.0
var _reduced_motion := false


func build_heading() -> void:
	set_process(false)
	add_theme_constant_override(&"separation", 3)
	custom_minimum_size.y = 22
	for i: int in RATIOS.size():
		var cell := _cell(i)
		if HEADER_ICONS[i] != null:
			var icon := UiParts.icon(HEADER_ICONS[i], 17)
			cell.add_child(icon)
			icon.set_anchors_and_offsets_preset(PRESET_CENTER)
			icon.offset_left = -8.5
			icon.offset_right = 8.5
			icon.offset_top = -8.5
			icon.offset_bottom = 8.5
		cell.tooltip_text = tr(HEADER_KEYS[i])
		cell.accessibility_name = cell.tooltip_text


func build(rune: Dictionary) -> void:
	entry = rune
	process_priority = 1
	set_process(false)
	visibility_changed.connect(_sync_cycle_processing)
	custom_minimum_size.y = ROW_HEIGHT
	add_theme_constant_override(&"separation", 3)
	var name_cell := _cell(0)
	detail = Button.new()
	detail.flat = true
	detail.mouse_filter = MOUSE_FILTER_PASS
	name_cell.add_child(detail)
	detail.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	detail.pressed.connect(detail_requested.emit)
	_portrait = UiParts.icon(rune.icon, 0)
	detail.add_child(_portrait)
	_portrait.set_anchors_and_offsets_preset(PRESET_CENTER_LEFT)
	_portrait.offset_top = -13
	_portrait.offset_bottom = 13
	_portrait.offset_right = 26
	# Use the original tier art as a compact semicircular wreath over the lower
	# half of the portrait. Never increase row height or obscure the center.
	_laurel = UiParts.icon(null, 0)
	_laurel.stretch_mode = TextureRect.STRETCH_SCALE
	_portrait.add_child(_laurel)
	_laurel.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	_laurel.offset_top = -13
	_laurel.offset_bottom = 2
	_laurel.hide()
	_seal = SealOverlay.new()
	_seal.medallion = true
	_portrait.add_child(_seal)
	_seal.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_name = UiParts.label("", 10)
	_name.clip_text = true
	_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_name.mouse_filter = MOUSE_FILTER_IGNORE
	detail.add_child(_name)
	_name.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_name.offset_left = 27
	_name.resized.connect(func() -> void: UiParts.fit_text(_name, _name.text, 10))
	for i: int in range(1, 4):
		var cell := _cell(i)
		var value := UiParts.label("—", 10)
		value.clip_text = true
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		value.mouse_filter = MOUSE_FILTER_IGNORE
		cell.add_child(value)
		value.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		value.offset_bottom = -4
		if i == 3:
			value.resized.connect(_fit_income)
		else:
			value.resized.connect(func() -> void: UiParts.fit_text(value, value.text, 10))
		_labels.append(value)
	var action_cell := _cell(4)
	action = UiParts.button("")
	action.custom_minimum_size = Vector2(44, 44)
	action.theme_type_variation = &"ShopPrice"
	action.clip_text = true
	action.expand_icon = true
	action.add_theme_constant_override(&"icon_max_width", 12)
	action_cell.add_child(action)
	action.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	action.offset_top = 0
	action.offset_bottom = 0
	action.resized.connect(_fit_action)
	action.pressed.connect(func() -> void: action_requested.emit(entry.id, _kind))
	_amber = (action.get_theme_stylebox(&"disabled", &"ShopPrice") as StyleBoxTexture).duplicate()
	_amber.modulate_color = Color("#ffe0a1")


func _cell(index: int) -> Control:
	var cell := Control.new()
	cell.mouse_filter = MOUSE_FILTER_PASS
	cell.size_flags_horizontal = SIZE_EXPAND_FILL
	cell.size_flags_stretch_ratio = RATIOS[index]
	add_child(cell)
	return cell


func refresh(view: Dictionary) -> void:
	var state: Dictionary = view.runes[entry.id]
	var quote: Dictionary = view.rune_actions[entry.id]
	_refresh_cycle(state, view)
	UiParts.fit_text(_name, UiParts.rune_name(entry).trim_suffix(" Ấn").trim_suffix(" Rune"), 10)
	detail.accessibility_name = UiParts.rune_name(entry)
	var mastery: Dictionary = view.get("mastery_details", {}).get(entry.id, {})
	_laurel.texture = MasteryBadges.TEXTURES.get(mastery.get("tier", "")) if state.unlocked else null
	_laurel.visible = _laurel.texture != null
	if _laurel.visible:
		detail.accessibility_name += " · " + tr("mastery.action") % [tr("stat.mastery"), roundi(mastery.bonus * 100)]
	_seal.display(SealOverlay.State.OPEN if state.unlocked else SealOverlay.State.SEALED, view.reduced_motion)
	_portrait.modulate = Color.WHITE if state.unlocked else Color("#a79ab7")
	UiParts.fit_text(_labels[0], "%d/%d" % [state.level, quote.cap] if state.unlocked else "—", 10)
	var rank_text := "%d/%d" % [state.ascension, quote.rank_cap] if quote.has("rank_cap") else str(state.ascension)
	UiParts.fit_text(_labels[1], rank_text if state.unlocked else "—", 10)
	_income_value = view.get("rune_income", {}).get(entry.id, {}) if state.unlocked else {}
	_fit_income()
	_kind = "ascend" if quote.maxed else ("buy" if state.unlocked else "unlock")
	var ascension := _kind == "ascend"
	var rank_maxed: bool = quote.get("rank_maxed", false)
	action.disabled = not view.active or rank_maxed or (not quote.ascend_allowed if ascension else not quote.allowed)
	_price_value = {} if ascension else quote.cost
	action.icon = null if ascension else ESSENCE
	action.text = tr("rune.rank_maxed" if rank_maxed else "action.ascend") if ascension else UiParts.wallet_number(quote.cost)
	action.tooltip_text = RuneCard.rank_tooltip(quote) if rank_maxed else (tr("action.ascend") if ascension else (tr("rune.buy_format") % [quote.count, action.text] if state.unlocked else tr("rune.unlock_format") % action.text))
	action.accessibility_name = UiParts.rune_name(entry) + " · " + action.tooltip_text
	for style: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed"]:
		if ascension:
			action.add_theme_stylebox_override(style, _amber)
		elif action.has_theme_stylebox_override(style):
			action.remove_theme_stylebox_override(style)
	_fit_action()


func _fit_income() -> void:
	if _labels.size() < 3:
		return
	if _income_value.is_empty():
		UiParts.fit_text(_labels[2], "—", 10)
	else:
		PriceDisplay.fit_amount_label(_labels[2], _income_value, 10)


func _fit_action() -> void:
	if not _price_value.is_empty():
		PriceDisplay.fit(action, _price_value, 10)
		return
	var font := action.get_theme_font(&"font")
	var budget := action.size.x - maxf(action.get_theme_stylebox(&"normal").get_minimum_size().x, action.get_theme_stylebox(&"disabled").get_minimum_size().x) - 2.0
	var width := font.get_string_size(action.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
	var fitted := 10 if width <= 0.0 or budget <= 0.0 else clampi(int(10 * budget / width), 8, 10)
	action.add_theme_font_size_override(&"font_size", fitted)


func _refresh_cycle(state: Dictionary, view: Dictionary) -> void:
	var was_unlocked := _cycle_unlocked
	_cycle_unlocked = state.unlocked
	_phase = state.phase
	_reduced_motion = view.reduced_motion
	var timing: Dictionary = view.get("cycle_timing", {}).get(entry.id, {})
	_period = timing.get("period", INF)
	_committed_remaining = timing.get("committed_remaining", -1.0) if view.active else -1.0
	_rate = RuneCycleBar.fill_rate(_phase, _period, _committed_remaining, timing.get("step", 0.0))
	_sync_cycle_processing()
	_render_cycle(_committed_remaining - timing.get("remaining", _committed_remaining))
	if was_unlocked != _cycle_unlocked:
		queue_redraw()


func _sync_cycle_processing() -> void:
	set_process(_cycle_unlocked and is_visible_in_tree() and _committed_remaining > 0.0
		and _period > 1.0 and not _reduced_motion and cycle_remainder.is_valid())


func _process(_delta: float) -> void:
	if not cycle_remainder.is_valid():
		set_process(false)
		return
	var remainder: float = cycle_remainder.call()
	if remainder < 0.0:
		set_process(false)
		return
	_render_cycle(remainder)


func _render_cycle(remainder: float) -> void:
	var fraction := RuneCycleBar.display_phase(_phase, _period, _committed_remaining,
		_rate, maxf(0.0, remainder), _reduced_motion)
	if not is_equal_approx(fraction, _cycle_fraction):
		_cycle_fraction = fraction
		queue_redraw()


func _draw() -> void:
	if not _cycle_unlocked:
		return
	var left := 12.0
	var right := size.x - 8.0
	var y := size.y - 2.0
	draw_line(Vector2(left, y), Vector2(right, y), Color("#302638"), 2.0, true)
	if _cycle_fraction > 0.0:
		draw_line(Vector2(left, y), Vector2(lerpf(left, right, _cycle_fraction), y),
			entry.color, 2.0, true)
