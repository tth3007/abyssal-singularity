class_name LinhAnView
extends Control

## Presentational entry point. R4 composition root injects a read-only adapter
## whose intents persist atomically. This scene does not own clock or saves.
signal exit_requested
signal intent_failed(action: String)
signal gm_requested
const S = preload("res://scripts/ui/linh_an/linh_an_ui_skin.gd")
const LOGICAL_WIDTH := 320.0
const HEADER_Y := 9.0
const HEADER_HEIGHT := 124.0
const BODY_Y := 140.0
const FOOTER_HEIGHT := 50.0
const FOOTER_GAP := 8.0
const CLOSE_GUARD_MS := 350

var _adapter: LinhAnUIAdapter
var _surface: Control
var _background: ColorRect
var _clouds: Array[TextureRect] = []
var _header: Panel
var _body: Panel
var _footer: Panel
var _count: Label
var _essence: Label
var _wallet_grid: Button
var _wallet_icons: Array[TextureRect] = []
var _wallet_amounts: Array[Label] = []
var _line_tiers: Array[int] = []
var _tier_flashes: Node2D
var _last_flash_count := 0
var _mode_buttons: Array[Button] = []
var _rows: Array[LinhAnSigilRow] = []
var _scroll: ScrollContainer
var _overlay: ColorRect
var _exchange: LinhAnExchangeView
var _claims: LinhAnClaimView
var _claim_open: Button
var _claim_dot: LinhAnStamp
var _claim_quote: LinhAnQuote
var _settings: Panel
var _blocking := false
var _gm_enabled := false
var _save_warning: Panel
var _last_key := ""
var _refresh_elapsed := 0.0
# Suppress click-through after the player closes a modal with a button.
var _closed_until := 0


func bind(adapter: LinhAnUIAdapter, gm_enabled := false) -> void:
	assert(_adapter == null)
	_adapter = adapter
	_gm_enabled = gm_enabled
	_build()
	_layout()
	refresh(true)


func _ready() -> void:
	resized.connect(_layout)
	set_process(true)


func _build() -> void:
	_surface = Control.new()
	_surface.name = "LogicalSurface"
	_surface.theme = preload("res://resources/themes/dark_fantasy.tres")
	add_child(_surface)
	_surface.clip_contents = true
	_background = S.fill(_surface, Rect2(0, 0, 320, 711), Color("#0c0617"))
	for opacity: float in [0.62, 0.60, 0.40]:
		var cloud := S.picture(_surface, S.BG, Rect2(0, 0, 320, 320))
		cloud.modulate.a = opacity
		_clouds.append(cloud)
	_header = S.panel(_surface, Rect2(7, HEADER_Y, 306, HEADER_HEIGHT))
	_header.name = "Header"
	_build_header()
	_body = S.panel(_surface, Rect2(7, BODY_Y, 306, 500))
	_body.name = "LinhAnBody"
	_body.gui_input.connect(_passive_scroll)
	_build_body()
	_save_warning = S.panel(_surface, Rect2(7, 135, 306, 26))
	S.label(_save_warning, "Không thể lưu. Sẽ thử lại.", Rect2(8, 0, 290, 26), 10, S.RED, HORIZONTAL_ALIGNMENT_CENTER)
	_save_warning.hide()
	_footer = S.panel(_surface, Rect2(7, 650, 306, FOOTER_HEIGHT))
	_footer.name = "Footer"
	_build_footer()
	_overlay = S.fill(_surface, Rect2(0, 0, 320, 711), Color(0, 0, 0, 0.66))
	_overlay.name = "ModalOverlay"
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_exchange = LinhAnExchangeView.new()
	_exchange.name = "ExchangeView"
	_overlay.add_child(_exchange)
	_exchange.setup(_adapter)
	_exchange.closed.connect(_close_by_tap)
	_exchange.intent.connect(_dispatch)
	_claims = LinhAnClaimView.new()
	_claims.name = "AnLenhView"
	_overlay.add_child(_claims)
	_claims.setup(_adapter)
	_claims.closed.connect(_close_by_tap)
	_claims.intent.connect(_dispatch)
	_claims.hide()
	_settings = S.panel(_overlay, Rect2(10, 0, 300, 160))
	_settings.mouse_filter = Control.MOUSE_FILTER_STOP
	S.picture(_settings, S.SETTINGS, Rect2(13, 5, 28, 28))
	S.label(_settings, "Cài đặt", Rect2(50, 5, 200, 30), 15, S.INK, HORIZONTAL_ALIGNMENT_CENTER)
	S.rule(_settings, 39, 280, 10)
	S.label(_settings, "Ngôn ngữ", Rect2(16, 55, 126, 37), 11)
	S.label(_settings, "Tiếng Việt", Rect2(150, 55, 133, 37), 11, S.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	var close := S.button(_settings, Rect2(105, 106, 90, 44), "Đóng", false, false)
	close.pressed.connect(_close_by_tap)
	if _gm_enabled:
		_settings.size.y = 210
		close.position.y = 156
		var gm_btn := S.button(_settings, Rect2(128, 99, 44, 44), "", false, false, preload("res://assets/ui/qa/gm_tool_crystal.png"), Vector2(30, 30))
		gm_btn.name = "OpenGM"
		gm_btn.tooltip_text = "GM QA"
		gm_btn.accessibility_name = "GM QA"
		gm_btn.pressed.connect(func() -> void: gm_requested.emit())
	_overlay.hide()
	_exchange.hide()
	_settings.hide()


func _build_header() -> void:
	S.picture(_header, S.ESSENCE, Rect2(10, 6, 28, 29))
	_essence = S.label(_header, "10", Rect2(44, 0, 162, 42), 16)
	var exchange_btn := S.button(_header, Rect2(211, 0, 44, 44), "", true, true, S.EXCHANGE, Vector2(30, 30))
	exchange_btn.name = "OpenExchange"
	exchange_btn.tooltip_text = "Đổi Thạch"
	exchange_btn.accessibility_name = "Đổi Thạch"
	exchange_btn.pressed.connect(open_exchange)
	var settings_btn := S.button(_header, Rect2(255, 0, 44, 44), "", false, false, S.SETTINGS, Vector2(30, 30))
	settings_btn.tooltip_text = "Cài đặt"
	settings_btn.accessibility_name = "Cài đặt"
	settings_btn.pressed.connect(open_settings)
	S.rule(_header, 42, 288, 9)
	# The entire icon-only wallet grid is one 72 px tall touch target.
	var grid := Button.new()
	_wallet_grid = grid
	grid.name = "WalletGrid"
	grid.flat = true
	grid.mouse_filter = Control.MOUSE_FILTER_STOP
	grid.tooltip_text = "Xem và đổi Thạch"
	grid.accessibility_name = "Xem và đổi Thạch"
	S.place(grid, _header, Rect2(8, 46, 288, 72))
	grid.pressed.connect(open_exchange)
	for index in _adapter.config.sigils.size():
		var item := _adapter.config.sigils[index]
		@warning_ignore("integer_division")
		var row := index / 3
		var col := index % 3
		_wallet_icons.append(S.picture(grid, S.texture("stones", item.id), Rect2(col * 96 + 10, row * 24 + 2, 20, 20)))
		_wallet_amounts.append(S.label(grid, "—", Rect2(col * 96 + 39, row * 24, 55, 24), 12, S.LOCKED))
	for i in [1, 2]:
		S.fill(grid, Rect2(i * 96, 0, 0.65, 72), S.DIVIDER)
		S.fill(grid, Rect2(0, i * 24, 288, 0.65), S.DIVIDER)
	_tier_flashes = Node2D.new()
	_tier_flashes.name = "CuuCungFlash"
	grid.add_child(_tier_flashes)


func _build_body() -> void:
	_count = S.label(_body, "Linh Ấn (1/9)", Rect2(13, 7, 280, 25), 14, S.INK, HORIZONTAL_ALIGNMENT_CENTER)
	_claim_open = S.button(_body, Rect2(6, 29, 44, 44), "", false, false, null, Vector2(27, 27))
	_claim_open.name = "OpenAnLenh"
	_claim_open.tooltip_text = "Ấn Lệnh"
	_claim_open.accessibility_name = "Ấn Lệnh"
	var mark := LinhAnStamp.new()
	mark.set_kind(LinhAnStamp.Kind.LIST)
	S.place(mark, _claim_open, Rect2(12, 12, 20, 20))
	_claim_dot = LinhAnStamp.new()
	_claim_dot.set_kind(LinhAnStamp.Kind.READY)
	S.place(_claim_dot, _claim_open, Rect2(34, 1, 8, 8))
	_claim_dot.hide()
	_claim_open.pressed.connect(open_claims)
	for i in range(4):
		var mode: int = LinhAnState.BUY_MODES[i]
		var title: String = ["x1", "x10", "x100", "MAX"][i]
		var x: int = [104, 151, 198, 245][i]
		var w: int = [36, 40, 42, 42][i]
		var button := S.button(_body, Rect2(x, 29, 44, 44), title, i == 0, false, null, Vector2(w, 23))
		button.pressed.connect(func() -> void: _dispatch("mode", "", mode))
		_mode_buttons.append(button)
	S.rule(_body, 71, 290, 8)
	_scroll = ScrollContainer.new()
	_scroll.name = "SigilScroll"
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_scroll.scroll_deadzone = 6
	S.place(_scroll, _body, Rect2(8, 74, 294, 423))
	var list := VBoxContainer.new()
	list.name = "SigilRows"
	list.add_theme_constant_override("separation", 0)
	_scroll.add_child(list)
	for i in _adapter.config.sigils.size():
		var row := LinhAnSigilRow.new()
		list.add_child(row)
		row.setup(_adapter.config.sigils[i], i)
		row.action_allowed = func() -> bool: return not _blocking and not _overlay.visible and not _close_guarded()
		row.intent.connect(func(action: String, id: String) -> void: _dispatch(action, id, _adapter.mode()))
		_rows.append(row)


func _build_footer() -> void:
	for i in range(5):
		var x := 3 + i * 60
		var nav := Control.new()
		nav.mouse_filter = Control.MOUSE_FILTER_IGNORE
		S.place(nav, _footer, Rect2(x, 2, 58, 46))
		if i == 0:
			S.panel(nav, Rect2(0, 0, 58, 46)).mouse_filter = Control.MOUSE_FILTER_IGNORE
		else:
			S.fill(nav, Rect2(0, 5, 0.65, 36), S.DIVIDER)
		var icon := S.picture(nav, S.NAV_TEXTURES[i], Rect2(10, 2, 38, 42))
		icon.modulate = Color.WHITE if i == 0 else Color(0.65, 0.65, 0.65, 0.55)
		if i > 0:
			var seal := LinhAnSeal.new()
			S.place(seal, nav, Rect2(10, 4, 38, 38))
		nav.tooltip_text = S.NAV_NAMES[i] if i == 0 else "Phong ấn · " + S.NAV_NAMES[i]


func _layout() -> void:
	if _surface == null or size.x <= 0 or size.y <= 0:
		return
	var scale_factor := size.x / LOGICAL_WIDTH
	var height := size.y / scale_factor
	_surface.scale = Vector2.ONE * scale_factor
	_surface.size = Vector2(LOGICAL_WIDTH, height)
	_background.size = _surface.size
	_clouds[0].position = Vector2(-98, 35)
	_clouds[0].size = Vector2(492, 492)
	_clouds[1].position = Vector2(-68, height * 0.56)
	_clouds[1].size = Vector2(465, 465)
	_clouds[2].position = Vector2(71, -87)
	_clouds[2].size = Vector2(320, 320)
	_footer.position.y = height - FOOTER_HEIGHT - FOOTER_GAP
	_body.position.y = BODY_Y + (24 if _save_warning.visible else 0)
	_body.size.y = maxf(99, _footer.position.y - _body.position.y - 6)
	_scroll.size.y = maxf(24, _body.size.y - 84)
	_overlay.size = _surface.size
	_settings.position.y = (height - _settings.size.y) / 2
	if _claims.visible:
		_claims.layout(height)
	if _exchange.visible:
		var state := _adapter.snapshot()
		_exchange.layout(height, _unlocked(state))


func _unlocked(state: LinhAnState) -> int:
	var count := 0
	for definition in _adapter.config.sigils:
		if state.sigils[definition.id].level > 0:
			count += 1
	return count


func _process(delta: float) -> void:
	if _adapter == null or _blocking:
		return
	# A cheap refresh cadence, not a continuous quote loop. Only changed
	# economical inputs invoke quote methods; progress follows phase separately.
	_refresh_elapsed += delta
	if _refresh_elapsed >= 0.1:
		_refresh_elapsed = 0.0
		refresh()


func refresh(force := false) -> void:
	if _adapter == null:
		return
	var state := _adapter.snapshot()
	if state == null:
		return
	for row in _rows:
		row.progress(state.sigils[row.definition.id])
	var key := _adapter.fingerprint(state)
	if not force and key == _last_key:
		return
	_last_key = key
	S.fit(_essence, S.format_amount(state.essence), 16)
	_essence.tooltip_text = "Tinh Hoa: " + state.essence.serialize()
	S.fit(_count, "Linh Ấn (%d/9)" % _unlocked(state), 14)
	var previous := ""
	var bonus := state.production_bonus(_adapter.config)
	_refresh_tier_flashes(state)
	var wallet_details := PackedStringArray()
	for i in _rows.size():
		var row := _rows[i]
		var entry := state.sigils[row.definition.id]
		var opened := entry.level > 0
		_wallet_icons[i].modulate = Color.WHITE if opened else Color(0.5, 0.5, 0.5, 0.44)
		S.fit(_wallet_amounts[i], S.format_amount(entry.stones) if opened else "—", 12, S.INK if opened else S.LOCKED)
		_wallet_amounts[i].tooltip_text = row.definition.stone_name_vi + ": " + entry.stones.serialize()
		_wallet_amounts[i].accessibility_name = _wallet_amounts[i].tooltip_text
		wallet_details.append(_wallet_amounts[i].tooltip_text)
		row.refresh(_adapter, state, previous, bonus)
		previous = row.definition.name_vi
	_wallet_grid.tooltip_text = "Xem và đổi Thạch\n" + "\n".join(wallet_details)
	_wallet_grid.accessibility_name = _wallet_grid.tooltip_text
	_claim_quote = _adapter.quote("claim")
	_claim_dot.visible = LinhAnGame.can(_claim_quote)
	_claim_open.accessibility_name = "Ấn Lệnh · Có thưởng" if _claim_dot.visible else "Ấn Lệnh"
	if _claims.visible:
		_claims.refresh(state, _claim_quote, _surface.size.y)
	for i in range(4):
		S.button_style(_mode_buttons[i], LinhAnState.BUY_MODES[i] == _adapter.mode(), false)
	if _exchange.visible:
		_exchange.refresh(state, _surface.size.y)


func _dispatch(action: String, id: String, selection: int) -> void:
	if _blocking or _settings.visible or _close_guarded():
		return
	var exchange_action := action in ["percent", "keep", "exchange", "exchange_all"]
	if action == "claim":
		if not _claims.visible:
			return
	elif _claims.visible or exchange_action != _exchange.visible:
		return
	if exchange_action and not _exchange.exchange_active():
		return
	var previous_seal := _adapter.snapshot().broken_seals if action == "unlock" else -1
	var success := _adapter.dispatch(action, id, selection)
	if not success:
		intent_failed.emit(action)
	refresh(true)
	if success and action == "unlock" and previous_seal == 2:
		for row in _rows:
			if row.definition.id == id:
				row.flash_open()
				break


func set_save_warning(active: bool) -> void:
	if _save_warning != null and _save_warning.visible != active:
		_save_warning.visible = active
		_layout()


func _release_focus() -> void:
	var focus := get_viewport().gui_get_focus_owner()
	if focus != null:
		focus.release_focus()


func open_claims() -> void:
	if _blocking or _overlay.visible or _close_guarded():
		return
	_release_focus()
	_overlay.color = Color(0, 0, 0, 0.88)
	_overlay.show()
	_claims.show()
	_claims.begin(_adapter.snapshot(), _claim_quote, _surface.size.y)


func open_exchange() -> void:
	if _blocking or _overlay.visible or _close_guarded():
		return
	_release_focus()
	_settings.hide()
	_overlay.color = Color(0, 0, 0, 0.88)
	_overlay.show()
	_exchange.show()
	_exchange.layout(_surface.size.y, _unlocked(_adapter.snapshot()))
	_exchange.select_tab(0)


func open_settings() -> void:
	if _blocking or _overlay.visible or _close_guarded():
		return
	_release_focus()
	_exchange.hide()
	_overlay.show()
	_settings.show()


func settings_open() -> bool:
	return _gm_enabled and not _blocking and _settings.visible


func mount_gm(control: Control) -> void:
	set_blocking_overlay(true)
	_surface.add_child(control)
	control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func unmount_gm(control: Control) -> void:
	_release_focus()
	_surface.remove_child(control)
	control.queue_free()
	set_blocking_overlay(false)


func _close_guarded() -> bool:
	return Time.get_ticks_msec() < _closed_until


func _close_by_tap() -> void:
	if _blocking or not _overlay.visible:
		return
	guard_after_overlay_dismissal()
	close_popup()


func guard_after_overlay_dismissal() -> void:
	## Shared by the view and the composition root's final offline receipt.
	## Arm before removing the blocker; Back and internal closes do not arm it.
	_closed_until = Time.get_ticks_msec() + CLOSE_GUARD_MS


func close_popup() -> void:
	if _blocking:
		return
	_exchange.hide()
	_claims.hide()
	_settings.hide()
	_overlay.color = Color(0, 0, 0, 0.66)
	_overlay.hide()


func set_blocking_overlay(active: bool) -> void:
	## Composition root owns loading and offline reward layers; neither is
	## dismissible by Back. Normal UI is inaccessible while blocked.
	if active:
		_release_focus()
		close_popup()
	_blocking = active
	_overlay.visible = active or _exchange.visible or _settings.visible or _claims.visible


func handle_back() -> void:
	## Caller forwards Android WM_GO_BACK_REQUEST here (auto quit disabled).
	## This method never calls quit directly, preserving session save ownership.
	if _blocking:
		return
	if _exchange.visible or _settings.visible or _claims.visible:
		close_popup()
		return
	exit_requested.emit()


func _passive_scroll(event: InputEvent) -> void:
	# Touch/scroll on body outside the list moves the list, not its header.
	# Within list, ScrollContainer handles native touch pan and clipping.
	if event is InputEventScreenDrag:
		_scroll.scroll_vertical -= int(event.relative.y)
		accept_event()
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_scroll.scroll_vertical -= 40
			accept_event()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_scroll.scroll_vertical += 40
			accept_event()


## Non-blocking acknowledgement of a line tier increase; never on initial bind.
func _refresh_tier_flashes(state: LinhAnState) -> void:
	var tiers: Array[int] = []
	for i in LinhAnState.LINES.size():
		var tier := state.line_tier(LinhAnState.LINES[i], _adapter.config)
		tiers.append(tier)
		if _line_tiers.size() == LinhAnState.LINES.size() and tier > _line_tiers[i]:
			_flash_line(i)
	_line_tiers = tiers


func _flash_line(index: int) -> void:
	_last_flash_count += 1
	var frame := Line2D.new()
	frame.width = 1.1
	frame.default_color = Color(1.0, 0.83, 0.37, 0.95)
	frame.antialiased = true
	if index < 6:
		var rect := Rect2(2, index * 24 + 2, 284, 20) if index < 3 else Rect2((index - 3) * 96 + 2, 2, 92, 68)
		frame.points = PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end,
			Vector2(rect.position.x, rect.end.y)])
		frame.closed = true
	else:
		frame.points = PackedVector2Array([Vector2(48, 12), Vector2(240, 60)]) if index == 6 else PackedVector2Array([Vector2(240, 12), Vector2(48, 60)])
	_tier_flashes.add_child(frame)
	var fade := create_tween()
	fade.tween_interval(0.15)
	fade.tween_property(frame, "modulate:a", 0.0, 0.45)
	fade.tween_callback(frame.queue_free)
