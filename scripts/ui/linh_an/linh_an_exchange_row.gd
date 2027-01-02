class_name LinhAnExchangeRow
extends Control

signal exchange(id: String)

const S = preload("res://scripts/ui/linh_an/linh_an_ui_skin.gd")
const HEIGHT := 44
const WIDTH := 278
var definition: SigilDefinition
var _color: Color
var _balance: Label
var _rate: Label
var _reserve: Label
var _convert: LinhAnScrollButton


func setup(item: SigilDefinition, index: int) -> void:
	definition = item
	_color = S.PALETTE[index]
	custom_minimum_size = Vector2(WIDTH, HEIGHT)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_PASS
	S.picture(self, S.texture("stones", item.id), Rect2(3, 6, 23, 30))
	_balance = S.label(self, "", Rect2(29, 0, 48, HEIGHT), 11)
	_rate = S.label(self, "", Rect2(80, 0, 48, HEIGHT), 11, _color, HORIZONTAL_ALIGNMENT_CENTER)
	_reserve = S.label(self, "", Rect2(130, 0, 72, HEIGHT), 10, S.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_convert = S.button(self, Rect2(210, 0, 66, HEIGHT), "0", false, true, S.ESSENCE, Vector2(66, 34), true) as LinhAnScrollButton
	_convert.guarded_pressed.connect(func() -> void: exchange.emit(definition.id))
	for x: int in [78, 128, 204]:
		S.fill(self, Rect2(x, 0, 0.7, HEIGHT), S.DIVIDER)
	S.rule(self, HEIGHT - 1, WIDTH, 0, false)


func refresh(state: LinhAnState, quote: LinhAnQuote) -> void:
	var row := state.sigils[definition.id]
	var owned := row.stones
	var reserve: BigDecimal = quote.reserves[definition.id]
	var rate: BigDecimal = quote.rates[definition.id]
	var enough := owned.compare(reserve) >= 0
	S.fit(_balance, S.format_amount(owned), 11)
	_balance.tooltip_text = definition.stone_name_vi + ": " + owned.serialize()
	S.fit(_rate, "×" + S.format_amount(rate), 11, _color)
	S.fit(_reserve, ("" if enough else S.format_amount(owned) + "/") + S.format_amount(reserve, true), 10,
		S.GOLD if enough else S.RED)
	_reserve.tooltip_text = owned.serialize() + "/" + reserve.serialize()
	_convert.disabled = not LinhAnGame.can(quote)
	S.button_text(_convert, "+" + S.format_amount(quote.gain) if not _convert.disabled else "0", 10)
	S.button_style(_convert, false, true)
	_convert.tooltip_text = quote.gain.serialize() + " Tinh Hoa"
