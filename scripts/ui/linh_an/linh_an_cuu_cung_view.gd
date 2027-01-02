class_name LinhAnCuuCungView
extends Control

## Read-only Cửu Cung tab. Uses the authoritative state helpers, never modifies gameplay.
const S = preload("res://scripts/ui/linh_an/linh_an_ui_skin.gd")
const NAME := ["Ngang 1", "Ngang 2", "Ngang 3", "Dọc 1", "Dọc 2", "Dọc 3", "Chéo 1", "Chéo 2"]
const GRID_ORIGIN := Vector2(69, 66)
const STEP := 48
var _config: LinhAnConfig
var _icons: Array[TextureRect] = []
var _levels: Array[Label] = []
var _seals: Array[LinhAnSeal] = []
var _tier_labels: Array[Label] = []
var _gems: Array[Array] = []
var _tiers: Array[int] = []
var _bonus: Label
var _total: Label
var _nearest: Label
var _detail: Label
var _detail2: Label


func setup(config: LinhAnConfig) -> void:
	_config = config
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	S.label(self, "Cửu Cung", Rect2(0, 0, 280, 25), 14, S.INK, HORIZONTAL_ALIGNMENT_CENTER)
	_bonus = S.label(self, "+0% Thạch mỗi lượt", Rect2(0, 26, 280, 22), 15, S.GREEN, HORIZONTAL_ALIGNMENT_CENTER)
	_total = S.label(self, "", Rect2(0, 48, 280, 17), 10, S.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(9):
		var cell := S.panel(self, Rect2(GRID_ORIGIN + Vector2(i % 3, floori(i / 3.0)) * STEP, Vector2(44, 44)))
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var item := config.sigils[i]
		_icons.append(S.picture(cell, S.texture("sigils", item.id), Rect2(8, 2, 28, 28)))
		var seal := LinhAnSeal.new()
		S.place(seal, cell, Rect2(7, 1, 30, 30))
		_seals.append(seal)
		_levels.append(S.label(cell, "", Rect2(1, 29, 42, 13), 10, S.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	S.rule(self, 211, 280)
	var thresholds := PackedStringArray()
	for level in config.line_levels:
		thresholds.append(str(level))
	S.label(self, "8 đường · mốc " + " / ".join(thresholds), Rect2(0, 215, 280, 18), 10, S.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(8):
		var col := 0 if i < 4 else 1
		var y := 237 + (i % 4) * 21
		var x := col * 140
		S.label(self, NAME[i], Rect2(x + 2, y, 61, 20), 10)
		var icons: Array[ColorRect] = []
		for j in config.line_levels.size():
			var diamond := S.fill(self, Rect2(x + 66 + j * 10, y + 7, 5.0, 5.0), Color.WHITE)
			diamond.pivot_offset = diamond.size / 2
			diamond.rotation = PI / 4.0
			icons.append(diamond)
		_gems.append(icons)
		_tier_labels.append(S.label(self, "", Rect2(x + 107, y, 28, 20), 10, S.MUTED, HORIZONTAL_ALIGNMENT_RIGHT))
	S.rule(self, 323, 280)
	S.label(self, "Đường gần sáng nhất", Rect2(0, 325, 280, 18), 10, S.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_nearest = S.label(self, "", Rect2(0, 345, 280, 20), 11, S.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_detail = S.label(self, "", Rect2(0, 365, 280, 16), 10, S.INK, HORIZONTAL_ALIGNMENT_CENTER)
	_detail2 = S.label(self, "", Rect2(0, 381, 280, 16), 10, S.INK, HORIZONTAL_ALIGNMENT_CENTER)


func refresh(state: LinhAnState) -> void:
	_tiers.clear()
	var closest := -1
	var missing := 0
	var next_threshold := 0
	for i in range(_config.sigils.size()):
		var level := state.sigils[_config.sigils[i].id].level
		_icons[i].modulate = Color.WHITE if level > 0 else Color(1, 1, 1, 0.34)
		_seals[i].visible = level == 0
		S.fit(_levels[i], str(level) if level > 0 else "—", 10, S.GOLD if level > 0 else S.LOCKED)
	var total := 0
	for i in LinhAnState.LINES.size():
		var line: Array = LinhAnState.LINES[i]
		var tier := state.line_tier(line, _config)
		_tiers.append(tier)
		total += tier
		S.fit(_tier_labels[i], "%d/%d" % [tier, _config.line_levels.size()], 10, S.GOLD if tier > 0 else S.MUTED)
		for j in _gems[i].size():
			_gems[i][j].color = S.GOLD if j < tier else Color(0.4, 0.31, 0.48)
		if tier == _config.line_levels.size():
			continue
		var available := true
		var threshold := _config.line_levels[tier]
		var deficit := 0
		for id: String in line:
			var level := state.sigils[id].level
			available = available and level > 0
			deficit += maxi(0, threshold - level)
		if available and (closest < 0 or deficit < missing):
			closest = i
			missing = deficit
			next_threshold = threshold
	S.fit(_bonus, "+%d%% Thạch mỗi lượt" % state.production_bonus(_config), 15, S.GREEN)
	S.fit(_total, "Tổng bậc %d/%d · mỗi bậc +%d%%" % [total, _config.line_levels.size() * LinhAnState.LINES.size(), _config.bonus_percent_per_tier], 10, S.MUTED)
	_detail.text = ""
	_detail2.text = ""
	if closest < 0:
		S.fit(_nearest, "Đã sáng đủ 8 đường" if total == _config.line_levels.size() * LinhAnState.LINES.size() else "Mở đủ 3 Ấn trên một đường", 11, S.GOLD)
	else:
		S.fit(_nearest, "%s · mốc %d · thiếu %d cấp" % [NAME[closest], next_threshold, missing], 11, S.GOLD)
		var parts := PackedStringArray()
		for id: String in LinhAnState.LINES[closest]:
			var deficit := maxi(0, next_threshold - state.sigils[id].level)
			if deficit > 0:
				parts.append("%s +%d" % [_config.find_sigil(id).name_vi.trim_suffix(" Ấn"), deficit])
		var text := " · ".join(parts)
		if S.FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x > 280 and parts.size() > 1:
			S.fit(_detail, parts[0], 10)
			S.fit(_detail2, " · ".join(parts.slice(1)), 10)
		else:
			S.fit(_detail, text, 10)
	queue_redraw()


func _draw() -> void:
	# Gold connections are drawn beneath the tile frames. Only earned lines glow.
	for i in _tiers.size():
		if _tiers[i] == 0:
			continue
		var line: Array = LinhAnState.LINES[i]
		var first := _cell_center(line[0])
		var last := _cell_center(line[2])
		draw_line(first, last, Color(0.91, 0.69, 0.28, 0.65), 3, true)
		draw_line(first, last, S.GOLD, 1, true)


func _cell_center(id: String) -> Vector2:
	for i in _config.sigils.size():
		if _config.sigils[i].id == id:
			return GRID_ORIGIN + Vector2(i % 3, floori(i / 3.0)) * STEP + Vector2(22, 22)
	return Vector2.ZERO
