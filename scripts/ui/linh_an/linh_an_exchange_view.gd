class_name LinhAnExchangeView
extends Panel

signal closed
signal intent(action: String, id: String, value: int)

const S = preload("res://scripts/ui/linh_an/linh_an_ui_skin.gd")
const WIDTH := 300
const TABLE_TOP := 188
const TAB_TOP := 39
const TAB_SHIFT := 44
const CUNG_BODY_TOP := 86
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
var _viewport_height := 568.0
var _tab := 0
var _tab_buttons: Array[Button] = []
var _exchange_content: Control
var _cung: LinhAnCuuCungView
var _cung_close: Button
var _automatic: Label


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
	for i in range(2):
		var tab := S.button(self, Rect2(11 + i * 141, TAB_TOP, 137, 44),
			["Đổi Thạch", "Cửu Cung"][i], i == 0, false, null, Vector2(137, 32))
		tab.pressed.connect(func() -> void: select_tab(i))
		_tab_buttons.append(tab)
	_exchange_content = S.region(self, Rect2(0, TAB_SHIFT, WIDTH, 330))
	_exchange_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in range(3):
		var percent: int = LinhAnState.PERCENTS[i]
		var button := S.button(_exchange_content, Rect2(11 + i * 94, 39, 88, 44), str(percent) + "%",
			percent == 50, false, null, Vector2(88, 31))
		button.pressed.connect(func() -> void: intent.emit("percent", "", percent))
		_modes.append(button)
	S.rule(_exchange_content, 83, 280, 10)
	S.label(_exchange_content, "Giữ Thạch cần dùng", Rect2(15, 85, 208, 40), 11)
	_keep = S.button(_exchange_content, Rect2(229, 82, 57, 44), "Bật", true, true, null, Vector2(57, 25))
	_keep.pressed.connect(func() -> void: intent.emit("keep", "", int(not _adapter.snapshot().keep)))
	S.rule(_exchange_content, 124, 280, 10)
	for i in range(4):
		var left: int = [11, 89, 139, 215][i]
		var width: int = [78, 50, 76, 72][i]
		var title: String = ["Thạch", "Tỉ lệ", "Giữ / cần", "Đổi"][i]
		S.label(_exchange_content, title, Rect2(left, 125, width, 18), 10, S.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	S.rule(_exchange_content, 143, 280, 10, false)
	_table = ScrollContainer.new()
	_table.name = "ExchangeScroll"
	_table.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_table.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_table.scroll_deadzone = 6
	S.place(_table, _exchange_content, Rect2(10, TABLE_TOP - TAB_SHIFT, 283, 176))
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
	_cung = LinhAnCuuCungView.new()
	S.place(_cung, self, Rect2(10, CUNG_BODY_TOP, 280, 397))
	_cung.setup(adapter.config)
	_cung_close = S.button(self, Rect2(105, 324, 90, 48), "Đóng", false, true, null, Vector2(90, 42))
	_cung_close.pressed.connect(func() -> void: closed.emit())
	_automatic = S.label(self, "Tự động · Không tốn Thạch", Rect2(10, 300, 280, 18), 10, S.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_cung.hide()
	_cung_close.hide()
	_automatic.hide()


func select_tab(index: int) -> void:
	if index not in [0, 1]:
		return
	var focus := get_viewport().gui_get_focus_owner()
	if focus != null:
		focus.release_focus()
	_tab = index
	for i in _tab_buttons.size():
		S.button_style(_tab_buttons[i], _tab == i, false)
	_exchange_content.visible = _tab == 0
	_all.visible = _tab == 0
	_close.visible = _tab == 0
	_cung.visible = _tab == 1
	_cung_close.visible = _tab == 1
	_automatic.visible = _tab == 1
	if _tab == 0:
		_table.scroll_vertical = 0
	refresh(_adapter.snapshot(), _viewport_height)


func exchange_active() -> bool:
	return _tab == 0


func layout(height: float, unlocked: int) -> void:
	_viewport_height = height
	var desired := float(TABLE_TOP + LinhAnExchangeRow.HEIGHT * maxi(1, unlocked) + FOOTER)
	_height = height - 16 if _tab == 1 else minf(desired, height - 16)
	size = Vector2(WIDTH, _height)
	position = Vector2((320 - WIDTH) / 2, (height - _height) / 2)
	var table_height := maxf(44, _height - TABLE_TOP - FOOTER)
	_table.size.y = table_height
	_exchange_content.size.y = maxf(0, _height - TAB_SHIFT - FOOTER)
	var bottom := _height - FOOTER
	_bottom_rule.position.y = bottom
	_all.position.y = bottom + 4
	_close.position.y = bottom + 4
	_cung_close.position.y = bottom + 4
	_automatic.position.y = bottom - 19
	# Keep the compact 3x3 and rows readable on the 720x1280 target.
	var available := maxf(1.0, bottom - 21 - CUNG_BODY_TOP)
	var factor := minf(1.0, available / 397.0)
	_cung.scale = Vector2.ONE * factor
	_cung.position.x = (WIDTH - 280 * factor) / 2.0


func refresh(state: LinhAnState, height: float) -> void:
	if state == null:
		return
	if _tab == 1:
		_cung.refresh(state)
		var opened := 0
		for definition in _adapter.config.sigils:
			opened += int(state.sigils[definition.id].level > 0)
		layout(height, opened)
		return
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
