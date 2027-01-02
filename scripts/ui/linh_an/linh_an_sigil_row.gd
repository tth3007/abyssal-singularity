class_name LinhAnSigilRow
extends Control

signal intent(action: String, id: String)

const S = preload("res://scripts/ui/linh_an/linh_an_ui_skin.gd")
const HEIGHT := 56
const WIDTH := 290
var definition: SigilDefinition
var _index: int
var _icon: TextureRect
var _seal: LinhAnSeal
var _title: Label
var _level: Label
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
	S.place(_seal, self, Rect2(6, 10, 32, 32))
	_title = S.label(self, item.name_vi, Rect2(46, 2, 159, 18), 12)
	_level = S.label(self, "", Rect2(100, 2, 48, 18), 10, S.MUTED)
	_asc_icon = S.picture(self, S.ASCEND, Rect2(160, 5, 12, 12))
	_asc_count = S.label(self, "", Rect2(172, 2, 20, 18), 10, S.GOLD)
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
	if not _action.is_empty() and not _button.disabled:
		intent.emit(_action, definition.id)


func refresh(adapter: LinhAnUIAdapter, state: LinhAnState, previous: String) -> void:
	var row := state.sigils[definition.id]
	var unlocked := row.level > 0
	var quote: LinhAnQuote
	if not unlocked:
		quote = adapter.quote("unlock", definition.id)
	_seal.visible = not unlocked and quote == null
	_icon.modulate = Color.WHITE if unlocked or quote != null else Color(0.6, 0.6, 0.6, 0.52)
	_level.visible = unlocked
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
		_update_open(adapter, state, row)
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


func _update_open(adapter: LinhAnUIAdapter, state: LinhAnState, row: LinhAnState.Sigil) -> void:
	_title.position.y = 2
	var title_width := minf(S.FONT.get_string_size(definition.name_vi, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 3, 84.0)
	_title.size.x = title_width
	S.fit(_title, definition.name_vi, 12)
	var lv := "%d/%d" % [row.level, row.cap()]
	var lv_w := S.FONT.get_string_size(lv, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 2
	_level.position.x = 46 + title_width
	_level.size.x = lv_w
	S.fit(_level, lv, 10, S.MUTED)
	_asc_icon.position.x = _level.position.x + lv_w + 2
	_asc_count.position.x = _asc_icon.position.x + 12
	_asc_count.size.x = 205 - _asc_count.position.x
	S.fit(_asc_count, str(row.ascensions), 10, S.GOLD)
	_production.position = Vector2(62, 19)
	_production.size.x = 143
	S.fit(_production, "+" + S.format_decimal(str(row.output())) + " / %d giây" % definition.cycle_seconds, 10, S.PALETTE[_index])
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
	_title.size.x = 159
	S.fit(_title, definition.name_vi, 12)
	_production.position = Vector2(46, 17)
	_production.size.x = 159
	S.fit(_production, "%d giây / lượt" % definition.cycle_seconds, 10, S.MUTED)
	_require_essence.visible = true
	_require_gold.visible = true
	_require_gold.position = Vector2(60, 28)
	_require_gold.size.x = 145
	_require_essence.position.y = 29
	S.fit(_require_gold, S.format_amount(state.essence) + "/" + S.format_amount(quote.cost, true), 10, S.balance_color(state.essence, quote.cost))
	_require_amount.visible = true
	_require_amount.position = Vector2(46, 40)
	_require_amount.size.x = 159
	var enough := 0
	var details := PackedStringArray()
	for id in quote.stones:
		var required: BigDecimal = quote.stones[id]
		var owned := state.sigils[id].stones
		if owned.compare(required) >= 0:
			enough += 1
		details.append(adapter.config.find_sigil(id).stone_name_vi + ": " + owned.serialize() + "/" + required.serialize())
	var each := S.format_amount(definition.unlock_stones_each_prior, true)
	S.fit(_require_amount, "%d/%d loại đủ %s Thạch" % [enough, quote.stones.size(), each], 10,
		S.GOLD if enough == quote.stones.size() else S.RED)
	_action = "unlock"
	_button.disabled = not LinhAnGame.can(quote)
	S.button_icon_visible(_button, false)
	S.button_text(_button, "Mở Ấn")
	S.button_style(_button, false, true)
	_button.tooltip_text = "Mở " + definition.name_vi + " · " + quote.cost.serialize() + " Tinh Hoa\n" + "\n".join(details)


func progress(row: LinhAnState.Sigil) -> void:
	_fill.size.x = 159.0 * float(row.phase_ms) / float(definition.cycle_seconds * 1000)
