class_name LinhAnExchangeView
extends Panel

signal closed
signal intent(action: String, id: String, value: int)

const S = preload("res://scripts/ui/linh_an/linh_an_ui_skin.gd")
const WIDTH := 300
const TABLE_TOP := 144
const FOOTER := 58
var _adapter: LinhAnUIAdapter
var _modes: Array[Button] = []
var _keep: Button
var _all: Button
var _close: Button
var _table: ScrollContainer
var _rows: Array[LinhAnExchangeRow] = []
var _content: VBoxContainer
var _bottom_rule: ColorRect
var _height := 0.0


func setup(adapter: LinhAnUIAdapter) -> void:
	_adapter = adapter
	size = Vector2(WIDTH, 378)
	mouse_filter = Control.MOUSE_FILTER_STOP
	S.panel_art(self)
	S.picture(self, S.EXCHANGE, Rect2(13, 5, 30, 30))
	S.label(self, "Đổi Thạch", Rect2(50, 4, 200, 30), 15, S.INK, HORIZONTAL_ALIGNMENT_CENTER)
	var x := S.button(self, Rect2(WIDTH - 44, 0, 44, 44), "×", false, false, null, Vector2(29, 29))
	x.tooltip_text = "Đóng"
	x.pressed.connect(func() -> void: closed.emit())
	S.rule(self, 39, 280, 10)
	for i in range(3):
		var percent: int = LinhAnState.PERCENTS[i]
		var button := S.button(self, Rect2(11 + i * 94, 39, 88, 44), str(percent) + "%",
			percent == 50, false, null, Vector2(88, 31))
		button.pressed.connect(func() -> void: intent.emit("percent", "", percent))
		_modes.append(button)
	S.rule(self, 83, 280, 10)
	S.label(self, "Giữ Thạch cần dùng", Rect2(15, 85, 208, 40), 11)
	_keep = S.button(self, Rect2(229, 82, 57, 44), "Bật", true, true, null, Vector2(57, 25))
	_keep.pressed.connect(func() -> void: intent.emit("keep", "", int(not _adapter.snapshot().keep)))
	S.rule(self, 124, 280, 10)
	for i in range(4):
		var left: int = [11, 89, 139, 215][i]
		var width: int = [78, 50, 76, 72][i]
		var title: String = ["Thạch", "Tỉ lệ", "Giữ / cần", "Đổi"][i]
		S.label(self, title, Rect2(left, 125, width, 18), 10, S.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	S.rule(self, 143, 280, 10, false)
	_table = ScrollContainer.new()
	_table.name = "ExchangeScroll"
	_table.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_table.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_table.scroll_deadzone = 6
	S.place(_table, self, Rect2(10, TABLE_TOP, 283, 176))
	_content = VBoxContainer.new()
	_content.name = "ExchangeRows"
	_content.add_theme_constant_override("separation", 0)
	_table.add_child(_content)
	for i in adapter.config.sigils.size():
		var row := LinhAnExchangeRow.new()
		_content.add_child(row)
		row.setup(adapter.config.sigils[i], i)
		row.exchange.connect(func(id: String) -> void: intent.emit("exchange", id, 0))
		_rows.append(row)
	_bottom_rule = S.fill(self, Rect2(10, 320, 280, 0.7), S.LINE)
	_all = S.button(self, Rect2(11, 324, 207, 48), "Đổi 50% tất cả · +0", false, true, S.ESSENCE,
		Vector2(207, 42))
	_all.pressed.connect(func() -> void: intent.emit("exchange_all", "", 0))
	_close = S.button(self, Rect2(224, 324, 66, 48), "Đóng", false, false, null, Vector2(66, 42))
	_close.pressed.connect(func() -> void: closed.emit())


func layout(height: float, unlocked: int) -> void:
	var desired := float(TABLE_TOP + LinhAnExchangeRow.HEIGHT * maxi(1, unlocked) + FOOTER)
	_height = minf(desired, height - 16)
	size = Vector2(WIDTH, _height)
	position = Vector2((320 - WIDTH) / 2, (height - _height) / 2)
	var table_height := maxf(44, _height - TABLE_TOP - FOOTER)
	_table.size.y = table_height
	var bottom := TABLE_TOP + table_height
	_bottom_rule.position.y = bottom
	_all.position.y = bottom + 4
	_close.position.y = bottom + 4


func refresh(state: LinhAnState, height: float) -> void:
	for i in range(_modes.size()):
		S.button_style(_modes[i], LinhAnState.PERCENTS[i] == state.percent, false)
	S.button_text(_keep, "Bật" if state.keep else "Tắt")
	S.button_style(_keep, state.keep, state.keep)
	var unlocked := 0
	for row in _rows:
		var opened := state.sigils[row.definition.id].level > 0
		row.visible = opened
		if opened:
			unlocked += 1
			var quote := _adapter.quote("exchange", row.definition.id)
			if quote != null:
				row.refresh(state, quote)
	var all_quote := _adapter.quote("exchange_all")
	_all.disabled = not LinhAnGame.can(all_quote)
	var gain := S.format_amount(all_quote.gain) if all_quote != null else "0"
	S.button_text(_all, "Đổi %d%% tất cả · +%s" % [state.percent, gain], 11)
	S.button_style(_all, false, true)
	if all_quote != null:
		_all.tooltip_text = "Đổi tất cả · +" + all_quote.gain.serialize() + " Tinh Hoa"
	layout(height, unlocked)
