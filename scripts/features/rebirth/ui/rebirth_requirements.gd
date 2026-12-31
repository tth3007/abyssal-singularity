class_name RebirthRequirements
extends VBoxContainer

const ART := {
	"essence": preload("res://assets/ui/concept/essence.png"),
	"open": preload("res://assets/ui/concept/compass.png"),
	"blood": preload("res://assets/ui/icons/rune_detail_ascension.png"),
	"ascension": preload("res://assets/ui/icons/rune_detail_ascension.png"),
	"defaults": preload("res://assets/ui/icons/nav_resonance.png"),
	"form": preload("res://assets/ui/icons/nav_array.png"),
}

const SHARD := preload("res://assets/ui/concept/soul_stones.png")
const ACHIEVED := Color("#a5f68a")
const NEXT := Color("#ffe1a0")

var _cycle: Label
var _reward_icon: TextureRect
var _reward: Label
var _conditions_title: Label
var _milestone_title: OrnamentalTextSeparator
var _milestones: VBoxContainer
var _reset: Label
var _keep: Label
var _milestone_rows: Array[Dictionary] = []
var _progress: Label
var _bar: CosmicProgress
var _conditions: VBoxContainer
var _rows: Array[Dictionary] = []


func _ready() -> void:
	add_theme_constant_override(&"separation", 5)
	add_child(UiParts.thin_rule())
	var status := UiParts.row(self, 5)
	status.alignment = BoxContainer.ALIGNMENT_CENTER
	_cycle = UiParts.label("", 14)
	status.add_child(_cycle)
	_reward_icon = UiParts.icon(SHARD, 19)
	status.add_child(_reward_icon)
	_reward = UiParts.label("", 14)
	_reward.modulate = ACHIEVED
	status.add_child(_reward)
	_conditions = UiParts.stack(UiParts.compact_inset(UiParts.page_frame(self)), 0)
	_conditions_title = UiParts.label("", 15)
	_conditions_title.theme_type_variation = &"GildedHeading"
	_conditions.add_child(_conditions_title)
	_progress = UiParts.label("", 12)
	_progress.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_progress)
	_bar = CosmicProgress.new()
	_bar.custom_minimum_size.y = 8
	add_child(_bar)
	_milestone_title = OrnamentalTextSeparator.new()
	_milestone_title.font_size = 15
	add_child(_milestone_title)
	_milestones = UiParts.stack(UiParts.compact_inset(UiParts.page_frame(self)), 0)
	var summary := UiParts.stack(UiParts.compact_inset(UiParts.page_frame(self)), 0)
	_reset = UiParts.label("", 12)
	_keep = UiParts.label("", 12)
	for line: Label in [_reset, _keep]:
		line.clip_text = true
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		line.resized.connect(func() -> void: UiParts.fit_text(line, line.text, 12))
		summary.add_child(line)


func configure(config: Dictionary, talent_gate: int) -> void:
	var pairs: Dictionary = config.pairs
	var forms: Dictionary = config.forms
	for milestone: Array in [
		[pairs.blood_flame.ts, "hall"], [pairs.frost_storm.ts, "frost"],
		[forms.tu_linh.ts, "formation"], [pairs.shadow_soul.ts, "shadow"],
		[forms.luan_chuyen.ts, "rotation"], [config.rank_ts, "refinement"],
		[pairs.time_void.ts, "time"], [forms.ngung_hon.ts, "stasis"], [talent_gate, "transcendence"],
	]:
		if not _milestone_rows.is_empty():
			_milestones.add_child(UiParts.thin_rule())
		var row := UiParts.row(_milestones, 4)
		row.custom_minimum_size.y = 23
		var cycle := UiParts.label("TS %d" % milestone[0], 12)
		cycle.custom_minimum_size.x = 37
		row.add_child(cycle)
		var label := UiParts.label("", 13)
		label.clip_text = true
		label.size_flags_horizontal = SIZE_EXPAND_FILL
		label.resized.connect(func() -> void: UiParts.fit_text(label, label.text, 13))
		row.add_child(label)
		var status := UiParts.label("", 12)
		row.add_child(status)
		var lock := UiParts.padlock()
		lock.size_flags_vertical = SIZE_SHRINK_CENTER
		row.add_child(lock)
		_milestone_rows.append({"ts": milestone[0], "key": milestone[1], "label": label, "status": status, "lock": lock})


func _refresh_milestones(cycle: int) -> void:
	var marked_next := false
	for row: Dictionary in _milestone_rows:
		var achieved: bool = cycle >= row.ts
		var next := not achieved and not marked_next
		marked_next = marked_next or next
		UiParts.fit_text(row.label, tr("rebirth.milestone." + row.key), 13)
		row.label.theme_type_variation = &"" if achieved or next else &"MutedLabel"
		row.status.visible = achieved or next
		row.status.text = "✓" if achieved else tr("mastery.state.next")
		row.status.modulate = ACHIEVED if achieved else NEXT
		row.lock.visible = not achieved and not next
		row.label.accessibility_description = tr("mastery.state.reached" if achieved else
			("mastery.state.next" if next else "mastery.state.locked"))


func refresh(quote: RebirthQuote) -> void:
	_cycle.text = tr("rebirth.transition") % [quote.cycle, quote.cycle + 1]
	_reward_icon.visible = quote.ok
	_reward.visible = quote.ok
	if quote.ok:
		_reward.text = "+%s %s" % [UiParts.localized_number(quote.reward.serialize()), tr("currency.soul_shards")]
	_conditions_title.text = tr("rebirth.conditions")
	_milestone_title.label.text = tr("rebirth.milestones")
	UiParts.fit_text(_reset, tr("rebirth.reset_short"), 12)
	UiParts.fit_text(_keep, tr("rebirth.keep_short"), 12)
	_refresh_milestones(quote.cycle)
	var count := quote.requirements.size()
	while _rows.size() < count:
		_add_row()
	var met := 0
	for index: int in _rows.size():
		_rows[index].row.visible = index < count
		_rows[index].rule.visible = index < count
		if index < count:
			var item := quote.requirements[index]
			_display_row(_rows[index], item)
			met += int(item.met)
	_progress.text = tr("awakening.requirement_progress") % [met, count] if count > 0 else ""
	_bar.visible = count > 0
	if count > 0:
		_bar.display_fraction(float(met) / count)
		_bar.accessibility_name = _progress.text


func _add_row() -> void:
	var rule := UiParts.thin_rule()
	_conditions.add_child(rule)
	var row := UiParts.row(_conditions, 4)
	row.custom_minimum_size.y = 27
	var icon := UiParts.icon(null, 21)
	row.add_child(icon)
	var caption := UiParts.label("", 12)
	caption.clip_text = true
	caption.size_flags_horizontal = SIZE_EXPAND_FILL
	caption.resized.connect(func() -> void: UiParts.fit_text(caption, caption.text, 12))
	row.add_child(caption)
	var amounts := UiParts.label("", 12)
	amounts.custom_minimum_size.x = 112
	amounts.clip_text = true
	amounts.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(amounts)
	var status := UiParts.label("", 14)
	status.custom_minimum_size.x = 14
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(status)
	_rows.append({"row": row, "rule": rule, "icon": icon, "caption": caption, "amounts": amounts, "status": status})


func _display_row(row: Dictionary, item: Dictionary) -> void:
	row.icon.texture = ART[item.kind]
	var caption := tr("awakening.requirement." + item.kind)
	if item.kind == "ascension":
		caption = caption % item.level
	UiParts.fit_text(row.caption, caption, 12)
	UiParts.fit_text(row.amounts, "%s / %s" % [_amount(item.current), _amount(item.required)], 12)
	row.status.text = "✓" if item.met else "×"
	row.status.accessibility_name = tr("awakening.met" if item.met else "awakening.unmet")
	var color := AwakeningDisplay.MINT if item.met else Color("#f0a9b2")
	row.status.modulate = color
	row.amounts.modulate = color


func _amount(value: Variant) -> String:
	if value is Dictionary:
		return UiParts.localized_number(value)
	return str(value)
