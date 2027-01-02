class_name LinhAnSigilRow
extends Control

signal intent(action: String, id: String)

const S = preload("res://scripts/ui/linh_an/linh_an_ui_skin.gd")
const HEIGHT := 56
const WIDTH := 290
var definition: SigilDefinition
# Inject the parent input gate so a swallowed tap cannot arm the row guard.
var action_allowed: Callable
var _index: int
var _icon: TextureRect
var _focus_button: LinhAnScrollButton
var _focus_ring: Panel
var _focus_caption: Label
var _seal: LinhAnSeal
var _title: Label
var _level: Label
var _level_icon: TextureRect
var _stages: Array[LinhAnStamp] = []
var _next_tap := 0
const TAP_GUARD_MS := 350
var _asc_icon: TextureRect
var _asc_count: Label
var _production_icon: TextureRect
var _production: Label
var _require_essence: TextureRect
var _require_gold: Label
var _require_stone: TextureRect
var _require_amount: Label
var _track: ColorRect
var _fill: ColorRect
var _button: LinhAnScrollButton
var _action := ""


func setup(item: SigilDefinition, index: int) -> void:
	definition = item
	_index = index
	name = item.id
	custom_minimum_size = Vector2(WIDTH, HEIGHT)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_PASS
	_icon = S.picture(self, S.texture("sigils", item.id), Rect2(3, 8, 38, 38))
	_seal = LinhAnSeal.new()
	S.place(_seal, self, Rect2(3, 8, 38, 38))
	# Transparent, independent 44px hitbox; do not reuse the purchase button.
	_focus_button = LinhAnScrollButton.new()
	_focus_button.name = "FocusSigil"
	for style: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		_focus_button.add_theme_stylebox_override(style, StyleBoxEmpty.new())
	S.place(_focus_button, self, Rect2(0, 0, 44, HEIGHT - 1))
	_focus_button.guarded_pressed.connect(func() -> void: intent.emit("focus", definition.id))
	_focus_ring = Panel.new()
	var outline := StyleBoxFlat.new()
	outline.bg_color = Color.TRANSPARENT
	outline.set_border_width_all(1)
	outline.border_color = S.GOLD
	outline.set_corner_radius_all(4)
	_focus_ring.add_theme_stylebox_override("panel", outline)
	_focus_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	S.place(_focus_ring, self, Rect2(3, 3, 38, 38))
	for point: Vector2 in [Vector2(19, 0), Vector2(0, 19), Vector2(38, 19), Vector2(19, 38)]:
		var gem := S.fill(_focus_ring, Rect2(point - Vector2(1.5, 1.5), Vector2(3, 3)), S.GOLD)
		gem.pivot_offset = gem.size / 2
		gem.rotation = PI / 4.0
	_focus_caption = S.label(self, "Tụ Linh", Rect2(0, 42, 44, 12), 10, S.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_focus_ring.hide()
	_focus_caption.hide()
	_title = S.label(self, item.name_vi, Rect2(46, 2, 159, 18), 12)
	_level_icon = S.picture(self, preload("res://assets/ui/icons/rune_detail_level.png"), Rect2(124, 5, 10, 12))
	_level = S.label(self, "", Rect2(136, 2, 42, 18), 10, S.MUTED)
	_asc_icon = S.picture(self, S.ASCEND, Rect2(179, 5, 11, 12))
	_asc_count = S.label(self, "", Rect2(191, 2, 14, 18), 10, S.GOLD)
	for i in range(3):
		var mark := LinhAnStamp.new()
		S.place(mark, self, Rect2(152 + i * 17, 4, 14, 14))
		mark.hide()
		_stages.append(mark)
	_production_icon = S.picture(self, S.texture("stones", item.id), Rect2(46, 20, 13, 13))
	_production = S.label(self, "", Rect2(62, 19, 143, 15), 10)
	_require_essence = S.picture(self, S.ESSENCE, Rect2(46, 34, 12, 12))
	_require_gold = S.label(self, "", Rect2(60, 34, 72, 15), 10)
	_require_stone = S.picture(self, S.texture("stones", item.id), Rect2(132, 34, 12, 12))
	_require_amount = S.label(self, "", Rect2(146, 34, 59, 15), 10)
	_track = S.fill(self, Rect2(46, 50, 159, 2.5), Color("#393044"))
	_fill = S.fill(self, Rect2(46, 50, 0, 2.5), S.PALETTE[_index])
	_button = S.button(self, Rect2(211, 6, 76, 44), "0", false, true, S.ESSENCE, Vector2(76, 42), true) as LinhAnScrollButton
	_button.guarded_pressed.connect(_pressed)
	S.rule(self, 55, WIDTH)


func _pressed() -> void:
	if _action.is_empty() or _button.disabled:
		return
	if action_allowed.is_valid() and not bool(action_allowed.call()):
		return
	# Guard any transition of this same CTA (unlock, ascend, or upgrade to cap).
	# Consecutive upgrades with unchanged action remain immediate.
	var now := Time.get_ticks_msec()
	if now < _next_tap:
		return
	var action_before := _action
	if action_before == "unlock":
		_next_tap = now + TAP_GUARD_MS
	intent.emit(action_before, definition.id)
	if _action != action_before:
		_next_tap = maxi(_next_tap, Time.get_ticks_msec() + TAP_GUARD_MS)


func refresh(adapter: LinhAnUIAdapter, state: LinhAnState, previous: String, bonus: int) -> void:
	var row := state.sigils[definition.id]
	var unlocked := row.level > 0
	var quote: LinhAnQuote
	if not unlocked:
		quote = adapter.quote("unlock", definition.id)
	_seal.visible = not unlocked
	var focused := unlocked and state.focused_id == definition.id
	_focus_ring.visible = focused
	_focus_caption.visible = focused
	_focus_button.visible = unlocked
	_focus_button.disabled = focused
	_focus_button.tooltip_text = ("Đang Tụ Linh · " if focused else "Tụ Linh · ") + definition.name_vi
	_focus_button.accessibility_name = _focus_button.tooltip_text
	_icon.position.y = 3.0 if focused else 8.0
	_icon.modulate = Color.WHITE if unlocked else Color(1, 1, 1, 0.68 if quote != null else 0.34)
	_level.visible = unlocked
	_level_icon.visible = unlocked
	for i in range(3):
		var mark := _stages[i]
		mark.visible = quote != null and not unlocked
		if mark.visible:
			mark.set_kind(LinhAnStamp.Kind.DONE if i < state.broken_seals else (
				LinhAnStamp.Kind.CURRENT if i == state.broken_seals else LinhAnStamp.Kind.LOCKED))
	_asc_icon.visible = unlocked
	_asc_count.visible = unlocked
	_production_icon.visible = unlocked
	_track.visible = unlocked
	_fill.visible = unlocked
	_require_essence.visible = false
	_require_essence.position = Vector2(46, 34)
	_require_gold.visible = false
	_require_stone.visible = false
	_require_amount.visible = false
	_button.visible = unlocked or quote != null
	_action = ""
	if unlocked:
		_update_open(adapter, state, row, bonus)
	elif quote != null:
		_update_next(adapter, state, quote)
	else:
		_title.position.y = 8
		_title.size.x = 159
		S.fit(_title, definition.name_vi, 12, S.LOCKED)
		_production.position.x = 46
		_production.position.y = 26
		_production.size.x = 159
		S.fit(_production, "Mở " + previous + " trước", 10, S.LOCKED)
	progress(row)


func _update_open(adapter: LinhAnUIAdapter, state: LinhAnState, row: LinhAnState.Sigil, bonus: int) -> void:
	_title.position.y = 2
	# Three fixed columns; long names fit without shifting level/ascension.
	_title.size.x = 76
	S.fit(_title, definition.name_vi, 12)
	S.fit(_level, "%d/%d" % [row.level, row.cap()], 10, S.MUTED)
	S.fit(_asc_count, str(row.ascensions), 10, S.GOLD)
	_production.position = Vector2(62, 19)
	_production.size.x = 143
	var seconds := float(definition.cycle_units()) / (1000 * state.units_per_ms(row.id, adapter.config))
	var duration := String.num(seconds, 1).trim_suffix(".0").replace(".", ",")
	S.fit(_production, "+%s / %s giây" % [S.format_decimal(str(row.production(bonus))), duration],
		10, S.PALETTE[_index])
	var quote: LinhAnQuote
	if row.at_ascension():
		quote = adapter.quote("ascend", definition.id)
		_action = "ascend"
		_button.disabled = not LinhAnGame.can(quote)
		S.button_icon_visible(_button, false)
		S.button_text(_button, "Thăng Hoa", 10)
		S.button_style(_button, false, true, true)
		if quote != null:
			_require_essence.visible = true
			_require_gold.visible = true
			_require_stone.visible = true
			_require_amount.visible = true
			_require_gold.position = Vector2(60, 34)
			_require_gold.size.x = 67
			_require_stone.position.x = 128
			_require_amount.position = Vector2(142, 34)
			_require_amount.size.x = 63
			var required: BigDecimal = quote.stones[definition.id]
			S.fit(_require_gold, S.format_amount(quote.cost, true), 10, S.balance_color(state.essence, quote.cost))
			S.fit(_require_amount, S.format_amount(row.stones) + "/" + S.format_amount(required, true), 10,
				S.balance_color(row.stones, required))
			_button.tooltip_text = "Thăng Hoa · " + quote.cost.serialize() + " Tinh Hoa · " + required.serialize() + " " + definition.stone_name_vi
	elif row.level == row.cap():
		_button.disabled = true
		S.button_icon_visible(_button, false)
		S.button_text(_button, "Tối đa", 11)
		S.button_style(_button, false, true)
	else:
		quote = adapter.quote("upgrade", definition.id, adapter.mode())
		_action = "upgrade"
		_button.disabled = not LinhAnGame.can(quote)
		S.button_icon_visible(_button, true)
		# MAX with no affordability previews one real level, never a zero cost.
		var price := quote.cost if quote != null else BigDecimal.new()
		if quote != null and quote.levels == 0:
			var one := adapter.quote("upgrade", definition.id, 1)
			if one != null:
				price = one.cost
		S.button_text(_button, S.format_amount(price, true), 11)
		S.button_style(_button, false, true)
		_button.tooltip_text = "Nâng Ấn · " + price.serialize() + " Tinh Hoa"


func _update_next(adapter: LinhAnUIAdapter, state: LinhAnState, quote: LinhAnQuote) -> void:
	_title.position.y = 2
	_title.size.x = 100
	S.fit(_title, definition.name_vi, 12)
	_require_essence.visible = true
	_require_essence.position = Vector2(46, 20)
	_require_gold.visible = true
	_require_gold.position = Vector2(61, 19)
	_require_gold.size.x = 144
	S.fit(_require_gold, S.format_amount(quote.cost, true), 11, S.balance_color(state.essence, quote.cost))
	_production.position = Vector2(46, 35)
	_production.size.x = 159
	var details := PackedStringArray()
	if quote.seal == 3:
		var enough := 0
		for id in quote.stones:
			var required: BigDecimal = quote.stones[id]
			var owned := state.sigils[id].stones
			if owned.compare(required) >= 0:
				enough += 1
			details.append(adapter.config.find_sigil(id).stone_name_vi + ": " + owned.serialize() + "/" + required.serialize())
		var each := S.format_amount(definition.unlock_stones_each_prior, true)
		S.fit(_production, "%d/%d loại đủ %s Thạch" % [enough, quote.stones.size(), each], 10,
			S.GOLD if enough == quote.stones.size() else S.RED)
	else:
		S.fit(_production, "Phong %d/3" % quote.seal, 10, S.MUTED)
	_action = "unlock"
	_button.disabled = not LinhAnGame.can(quote)
	S.button_icon_visible(_button, false)
	S.button_text(_button, "Mở Ấn" if quote.seal == 3 else "Phá phong", 11)
	S.button_style(_button, false, true)
	_button.tooltip_text = _button.accessibility_name + " · " + definition.name_vi + " · " + quote.cost.serialize() + " Tinh Hoa" + (
		"\n" + "\n".join(details) if not details.is_empty() else "")


func progress(row: LinhAnState.Sigil) -> void:
	_fill.size.x = 159.0 * float(row.phase_units) / float(definition.cycle_units())

## Brief non-blocking acknowledgement after a durable final seal commit.
func flash_open() -> void:
	for i in range(3):
		var mark := LinhAnStamp.new()
		mark.set_kind(LinhAnStamp.Kind.DONE)
		S.place(mark, self, Rect2(4 + 12 * i, 36, 11, 11))
		var fade := create_tween()
		fade.tween_property(mark, "modulate:a", 0.0, 0.18)
		fade.tween_callback(mark.queue_free)
