class_name BreakthroughPanel
extends VBoxContainer

const ESSENCE := preload("res://assets/ui/concept/essence.png")
const ACHIEVED := Color("#a5f68a")
const UNMET := Color("#f0a9b2")
const NEXT := Color("#ffd273")

var page_mode := false
var _count_rule: OrnamentalTextSeparator
var _reward_box: PanelContainer
var _cycle: Label
var _reward: Label
var _reward_icon: TextureRect
var _requirements: PanelContainer
var _conditions_title: Label
var _condition_rows: Array[Dictionary] = []
var _summary: PanelContainer
var _reset: Label
var _keep: Label
var _array: SingularityArray
var _unlock_box: PanelContainer
var _unlock_title: Label
var _unlock_icon: TextureRect
var _unlock_text: Label
var _gift: Label
var _growth: Label
var _talents_lost: Label


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_PASS
	add_theme_constant_override(&"separation", 5)
	if page_mode:
		_count_rule = OrnamentalTextSeparator.new()
		_count_rule.font_size = 18
		add_child(_count_rule)
	else:
		add_child(UiParts.thin_rule())
	_reward_box = UiParts.page_frame(self)
	var reward := UiParts.stack(UiParts.compact_inset(_reward_box, Vector2(10, 8)), 2)
	_cycle = _line(reward, 14, true)
	_cycle.visible = not page_mode
	var row := UiParts.row(reward, 5)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	_reward_icon = UiParts.icon(get_theme_icon(&"matter", &"Singularity"), 21)
	row.add_child(_reward_icon)
	_reward = UiParts.label("", 14)
	_reward.modulate = ACHIEVED
	_reward.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(_reward)
	_requirements = UiParts.page_frame(self)
	var rules := UiParts.stack(UiParts.compact_inset(_requirements, Vector2(10, 8)), 0)
	_conditions_title = UiParts.label("", 15)
	_conditions_title.theme_type_variation = &"GildedHeading"
	rules.add_child(_conditions_title)
	_add_condition(rules, ResetPreview.REBIRTH_ICON, "singularity.cycle")
	_add_condition(rules, ESSENCE, "currency.essence")
	if not page_mode:
		_array = SingularityArray.new()
		add_child(_array)
		_build_unlock_preview()
	_summary = UiParts.page_frame(self)
	var summary := UiParts.stack(UiParts.compact_inset(_summary, Vector2(10, 8)), 4)
	_reset = _line(summary, 12, false)
	_reset.modulate = UNMET
	summary.add_child(UiParts.thin_rule())
	_keep = _line(summary, 12, false)
	_keep.modulate = NEXT
	_growth = _line(summary, 12, false)
	_growth.modulate = NEXT
	_talents_lost = _line(summary, 12, false)
	_talents_lost.modulate = UNMET


func _build_unlock_preview() -> void:
	_unlock_box = UiParts.page_frame(self)
	var contents := UiParts.stack(UiParts.compact_inset(_unlock_box, Vector2(10, 8)), 4)
	_unlock_title = UiParts.label("", 15)
	_unlock_title.theme_type_variation = &"GildedHeading"
	contents.add_child(_unlock_title)
	contents.add_child(UiParts.thin_rule())
	var row := UiParts.row(contents, 5)
	_unlock_icon = UiParts.icon(null, 24)
	row.add_child(_unlock_icon)
	_unlock_text = _line(row, 13, false)
	_gift = _line(contents, 13, true)
	_gift.modulate = ACHIEVED


func _refresh_unlock_preview(quote: BreakthroughQuote, view: Dictionary, read_only: bool) -> void:
	_unlock_box.hide()
	if read_only or not quote.ok:
		return
	for node: Dictionary in view.singularity.milestones:
		if node.stage == quote.count + 1:
			_unlock_title.text = tr("rebirth.milestones")
			var title := tr("singularity.array." + node.id)
			if node.factor != 1.0:
				title = title % UiParts.coefficient_number(node.factor)
			if quote.count == 0 and not view.purification.unlocked:
				title += "\n" + tr("nav.purification")
			if quote.count + 1 == view.dark_hall.gate and not view.dark_hall.unlocked:
				title += "\n" + tr("nav.dark_hall")
			UiParts.set_icon_art(_unlock_icon, SingularityArray.ICONS[node.id])
			_unlock_text.text = title
			_gift.visible = quote.is_final and quote.seal_gift > 0
			_gift.text = "+%d %s" % [quote.seal_gift, tr("currency.seal")]
			_unlock_box.show()
			return


func _add_condition(parent: VBoxContainer, icon: Texture2D, key: String) -> void:
	parent.add_child(UiParts.thin_rule())
	var row := UiParts.row(parent, 4)
	row.custom_minimum_size.y = 27
	row.add_child(UiParts.icon(icon, 21))
	var caption := UiParts.label("", 12)
	caption.clip_text = true
	caption.size_flags_horizontal = SIZE_EXPAND_FILL
	caption.resized.connect(func() -> void: UiParts.fit_text(caption, caption.text, 12))
	row.add_child(caption)
	var amount := UiParts.label("", 12)
	amount.custom_minimum_size.x = 112
	amount.clip_text = true
	amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	amount.resized.connect(func() -> void: UiParts.fit_text(amount, amount.text, 12))
	row.add_child(amount)
	var status := UiParts.label("", 14)
	status.custom_minimum_size.x = 14
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(status)
	_condition_rows.append({"key": key, "caption": caption, "amount": amount, "status": status})


func _condition(index: int, amount: String, met: bool) -> void:
	var row := _condition_rows[index]
	UiParts.fit_text(row.caption, tr(row.key), 12)
	UiParts.fit_text(row.amount, amount, 12)
	row.status.text = "✓" if met else "×"
	row.status.accessibility_name = tr("awakening.met" if met else "awakening.unmet")
	var color := ACHIEVED if met else UNMET
	row.amount.modulate = color
	row.status.modulate = color


func _line(parent: Container, font_size: int, centered: bool) -> Label:
	var label := UiParts.wrapped("", font_size)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if centered else HORIZONTAL_ALIGNMENT_LEFT
	label.size_flags_horizontal = SIZE_EXPAND_FILL
	parent.add_child(label)
	return label


func refresh(quote: BreakthroughQuote, view: Dictionary, read_only: bool) -> void:
	if page_mode:
		_count_rule.label.text = "%d/%d" % [quote.count, quote.final_stage]
	_reward_box.visible = not read_only and (quote.ok or quote.converged)
	_requirements.visible = page_mode and not quote.converged
	_summary.visible = not read_only
	_cycle.text = tr("singularity.transition") % [quote.count, quote.count + 1]
	var reward := "+%s %s" % [UiParts.wallet_number(BigNumber.parse(str(quote.reward)).serialize()),
		tr("currency.dark_matter")]
	if quote.converged:
		reward = tr("currency.dark_matter") + " " + tr("singularity.rate") % UiParts.rate_number(view.singularity.rate)
	_reward.text = reward
	_conditions_title.text = tr("rebirth.conditions")
	_condition(0, "%d / %d" % [quote.ts, quote.required_ts], quote.ts >= quote.required_ts)
	_condition(1, "%s / %s" % [UiParts.wallet_number(view.economy.essence),
		UiParts.wallet_number(quote.threshold)], quote.fraction >= 1.0)
	var preserves := quote.is_final or quote.converged
	_growth.visible = not preserves
	_growth.text = tr("singularity.growth_hint")
	_talents_lost.visible = not read_only and not quote.talents_lost.is_empty()
	var names := PackedStringArray()
	for id: String in quote.talents_lost:
		names.append(tr("talent.node." + id))
	_talents_lost.text = tr("singularity.talents_lost") % ", ".join(names)
	_reset.text = tr("singularity.reset_none" if preserves else ("singularity.reset" if page_mode else "singularity.reset_short"))
	_keep.text = tr("singularity.keep_all" if preserves else ("singularity.keep" if page_mode else "singularity.keep_short"))
	if preserves:
		_keep.text += "\n" + tr("singularity.passive")
	if quote.is_final and quote.ok:
		_keep.text += "\n+%d %s" % [quote.seal_gift, tr("currency.seal")]
	if not page_mode:
		_array.visible = read_only
		if read_only:
			_array.refresh(view.singularity.milestones, quote)
		_refresh_unlock_preview(quote, view, read_only)
