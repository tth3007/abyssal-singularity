class_name LinhAnClaimView
extends Panel

## Milestone browser: only the current authoritative quote can be claimed.
## Browsing the nine sigils is entirely read-only.
signal closed
signal intent(action: String, id: String, value: int)

const S = preload("res://scripts/ui/linh_an/linh_an_ui_skin.gd")
const WIDTH := 300.0
const HEIGHT := 502.0
const TAP_GUARD_MS := 350
var _adapter: LinhAnUIAdapter
var _state: LinhAnState
var _quote: LinhAnQuote
var _selected := 0
var _next_tap := 0
var _total: Label
var _target: Panel
var _target_icon: TextureRect
var _objective: Label
var _progress: Label
var _bar_fill: ColorRect
var _bar_track: ColorRect
var _reward_icon: TextureRect
var _reward: Label
var _claim: Button
var _tiles: Array[Button] = []
var _tile_icons: Array[TextureRect] = []
var _tile_seals: Array[LinhAnSeal] = []
var _title: Label
var _table: ScrollContainer
var _markers: Array[LinhAnStamp] = []
var _requirements: Array[Label] = []
var _statuses: Array[Label] = []
var _reward_icons: Array[TextureRect] = []
var _rewards: Array[Label] = []
var _close: Button
var _bottom_rule: ColorRect


func setup(adapter: LinhAnUIAdapter) -> void:
	_adapter = adapter
	size = Vector2(WIDTH, HEIGHT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	S.panel_art(self)
	var list_mark := LinhAnStamp.new()
	list_mark.set_kind(LinhAnStamp.Kind.LIST)
	S.place(list_mark, self, Rect2(14, 9, 24, 24))
	S.label(self, "Ấn Lệnh", Rect2(45, 7, 210, 28), 15, S.INK, HORIZONTAL_ALIGNMENT_CENTER)
	_total = S.label(self, "0/54", Rect2(245, 8, 40, 26), 11, S.GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	S.rule(self, 40, 276, 12)
	_target = S.panel(self, Rect2(12, 47, 276, 55))
	_target_icon = S.picture(_target, S.texture("sigils", _adapter.config.sigils[0].id), Rect2(7, 8, 32, 32))
	_objective = S.label(_target, "", Rect2(46, 3, 145, 23), 11, S.GOLD)
	_bar_track = S.fill(_target, Rect2(46, 40, 94, 2.5), Color("#393044"))
	_bar_fill = S.fill(_target, Rect2(46, 40, 0, 2.5), S.GREEN)
	_progress = S.label(_target, "", Rect2(146, 25, 41, 23), 10, S.MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	_reward_icon = S.picture(_target, S.texture("stones", _adapter.config.sigils[0].id), Rect2(202, 4, 15, 15))
	_reward = S.label(_target, "", Rect2(218, 1, 49, 20), 11, S.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_claim = S.button(_target, Rect2(196, 9, 68, 44), "Nhận", false, true, null, Vector2(66, 25))
	_claim.name = "ClaimMilestone"
	_claim.pressed.connect(_claim_pressed)
	# each visual tile is 40 high; distinct ≥44 logical hitboxes
	for i in _adapter.config.sigils.size():
		var definition := _adapter.config.sigils[i]
		var second := i >= 5
		var column := i - 5 if second else i
		var w := 62.0 if second else 48.0
		var x := 20.0 + column * 65 if second else 16.0 + column * 54
		var button := S.button(self, Rect2(x, 106 + (44 if second else 0), w, 44), "", i == 0,
			false, null, Vector2(w, 40))
		button.name = "MilestoneTab_" + definition.id
		button.tooltip_text = definition.name_vi
		button.accessibility_name = "Xem Ấn Lệnh " + definition.name_vi
		var art := button.get_node("Visual") as Control
		_tile_icons.append(S.picture(art, S.texture("sigils", definition.id), Rect2((w - 23) / 2, 2, 23, 23)))
		var seal := LinhAnSeal.new()
		S.place(seal, art, Rect2((w - 23) / 2, 2, 23, 23))
		_tile_seals.append(seal)
		S.label(art, definition.name_vi.trim_suffix(" Ấn"), Rect2(3, 25, w - 6, 13), 10,
			S.INK, HORIZONTAL_ALIGNMENT_CENTER)
		button.pressed.connect(func() -> void: _select(i))
		_tiles.append(button)
	S.rule(self, 200, 276, 12)
	_title = S.label(self, "", Rect2(12, 203, 276, 22), 13, S.INK, HORIZONTAL_ALIGNMENT_CENTER)
	_table = ScrollContainer.new()
	_table.name = "MilestoneScroll"
	_table.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_table.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_table.scroll_deadzone = 6
	S.place(_table, self, Rect2(15, 229, 270, 204))
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 0)
	_table.add_child(list)
	for i in _adapter.config.milestones.size():
		var row := Control.new()
		row.custom_minimum_size = Vector2(263, 34)
		row.mouse_filter = Control.MOUSE_FILTER_PASS
		list.add_child(row)
		var stamp := LinhAnStamp.new()
		S.place(stamp, row, Rect2(3, 8, 15, 15))
		_markers.append(stamp)
		_requirements.append(S.label(row, "", Rect2(24, 0, 130, 19), 11))
		_statuses.append(S.label(row, "", Rect2(24, 17, 124, 14), 10, S.MUTED))
		_reward_icons.append(S.picture(row, S.texture("stones", _adapter.config.sigils[0].id), Rect2(156, 8, 18, 18)))
		_rewards.append(S.label(row, "", Rect2(177, 1, 82, 31), 12, S.GOLD, HORIZONTAL_ALIGNMENT_RIGHT))
		S.rule(row, 33, 263)
	_bottom_rule = S.fill(self, Rect2(15, 433, 270, 0.7), S.LINE)
	_close = S.button(self, Rect2(102, 447, 96, 44), "Đóng", true, true, null, Vector2(96, 38))
	_close.pressed.connect(func() -> void: closed.emit())


func layout(height: float) -> void:
	var h := minf(HEIGHT, height - 16)
	size = Vector2(WIDTH, h)
	position = Vector2((320 - WIDTH) / 2, (height - h) / 2)
	_table.size.y = maxf(34, h - 229 - 69)
	_bottom_rule.position.y = 229 + _table.size.y
	_close.position.y = h - 55


func begin(state: LinhAnState, quote: LinhAnQuote, height: float) -> void:
	if quote != null:
		for i in _adapter.config.sigils.size():
			if _adapter.config.sigils[i].id == quote.sigil_id:
				_selected = i
				break
	refresh(state, quote, height)


func refresh(state: LinhAnState, quote: LinhAnQuote, height: float) -> void:
	_state = state
	_quote = quote
	var count := 0
	for i in _adapter.config.sigils.size():
		var sigil := state.sigils[_adapter.config.sigils[i].id]
		count += sigil.claimed
		_tile_icons[i].modulate = Color.WHITE if sigil.level > 0 else Color(1, 1, 1, 0.40)
		_tile_seals[i].visible = sigil.level == 0
	S.fit(_total, "%d/%d" % [count, _adapter.config.sigils.size() * _adapter.config.milestones.size()], 11, S.GOLD)
	_update_target()
	_update_rows()
	layout(height)


func _select(index: int) -> void:
	_selected = index
	_update_rows()


func _update_target() -> void:
	var has_target := _quote != null
	_target_icon.visible = has_target
	_reward_icon.visible = has_target
	_reward.visible = has_target
	_claim.visible = has_target
	_progress.visible = has_target
	_bar_fill.visible = has_target
	_bar_track.visible = has_target
	if not has_target:
		_objective.position = Vector2(14, 11)
		_objective.size = Vector2(248, 30)
		_objective.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		S.fit(_objective, "Hoàn tất 54 mốc", 13, S.GREEN)
		return
	_objective.position = Vector2(46, 3)
	_objective.size = Vector2(145, 23)
	_objective.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var definition := _adapter.config.find_sigil(_quote.sigil_id)
	var milestone := _adapter.config.milestones[_quote.milestone - 1]
	_target_icon.texture = S.texture("sigils", definition.id)
	_reward_icon.texture = S.texture("stones", definition.id)
	S.fit(_objective, definition.name_vi + " · " + _requirement(milestone), 11, S.GOLD if _quote.can_apply else S.INK)
	S.fit(_reward, "+" + S.format_amount(_quote.reward), 11, S.GOLD)
	var percent := clampi(_quote.progress.multiply(BigDecimal.parse("100")).divide_floor(_quote.goal).serialize().to_int(), 0, 100)
	_bar_fill.size.x = 94.0 * percent / 100.0
	_bar_fill.color = S.GREEN if _quote.can_apply else S.GOLD
	var capped := _quote.goal if _quote.progress.compare(_quote.goal) > 0 else _quote.progress
	var progress_text := "%d%%" % percent if milestone.requires_ascension else (
		"%s/%s" % [capped.serialize(), _quote.goal.serialize()])
	S.fit(_progress, progress_text, 10, S.GREEN if _quote.can_apply else S.MUTED)
	_claim.disabled = not _quote.can_apply
	S.button_style(_claim, false, true)


func _requirement(milestone: LinhAnConfig.Milestone) -> String:
	return ("Thăng Hoa " if milestone.requires_ascension else "Cấp ") + str(milestone.target)


func _update_rows() -> void:
	if _state == null:
		return
	var definition := _adapter.config.sigils[_selected]
	var entry := _state.sigils[definition.id]
	S.fit(_title, "%s · %d/%d" % [definition.name_vi, entry.claimed, _adapter.config.milestones.size()], 13)
	for i in _tiles.size():
		S.button_style(_tiles[i], i == _selected, false)
	for i in _adapter.config.milestones.size():
		var m := _adapter.config.milestones[i]
		var done := i < entry.claimed
		var ready := entry.level > 0 and m.reached(entry.level, entry.ascensions)
		_markers[i].set_kind(LinhAnStamp.Kind.DONE if done else (
			LinhAnStamp.Kind.READY if ready else LinhAnStamp.Kind.LOCKED))
		S.fit(_requirements[i], _requirement(m), 11, S.INK if ready else S.MUTED)
		S.fit(_statuses[i], "Đã nhận" if done else ("Đã đạt" if ready else "Chưa đạt"), 10,
			S.GREEN if done else (S.GOLD if ready else S.LOCKED))
		_reward_icons[i].texture = S.texture("stones", definition.id)
		_reward_icons[i].modulate = Color.WHITE if ready else Color(1, 1, 1, 0.52)
		S.fit(_rewards[i], "+" + S.format_amount(m.reward), 12, S.GOLD if ready else S.MUTED)


func _claim_pressed() -> void:
	if _quote == null or _claim.disabled or not visible:
		return
	var now := Time.get_ticks_msec()
	if now < _next_tap:
		return
	_next_tap = now + TAP_GUARD_MS
	intent.emit("claim", _quote.sigil_id, _quote.milestone)
