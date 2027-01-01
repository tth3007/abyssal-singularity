class_name BreakthroughPanel
extends VBoxContainer

const MATTER := preload("res://assets/ui/icons/mvp2/dark_matter.png")

var _reward_box: PanelContainer
var _cycle: Label
var _reward: Label
var _requirements: PanelContainer
var _ts: Label
var _essence: Label
var _summary: PanelContainer
var _reset: Label
var _keep: Label
var _array := SingularityArray.new()


func _ready() -> void:
	add_theme_constant_override(&"separation", 5)
	add_child(UiParts.thin_rule())
	_reward_box = UiParts.page_frame(self)
	var reward := UiParts.stack(UiParts.compact_inset(_reward_box), 2)
	_cycle = _line(reward, 15, true)
	var row := UiParts.row(reward, 5)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(UiParts.icon(MATTER, 19))
	_reward = _line(row, 14, false)
	_reward.modulate = Color("#a5f68a")
	_requirements = UiParts.page_frame(self)
	var rules := UiParts.stack(UiParts.compact_inset(_requirements), 3)
	rules.add_child(UiParts.label("rebirth.conditions", 15))
	rules.add_child(UiParts.thin_rule())
	_ts = _line(rules, 13, false)
	rules.add_child(UiParts.thin_rule())
	_essence = _line(rules, 13, false)
	add_child(_array)
	_summary = UiParts.page_frame(self)
	var summary := UiParts.stack(UiParts.compact_inset(_summary), 4)
	_reset = _line(summary, 12, false)
	_reset.modulate = Color("#f0a9b2")
	_keep = _line(summary, 12, false)
	_keep.modulate = Color("#ffd273")


func _line(parent: Container, font_size: int, centered: bool) -> Label:
	var label := UiParts.wrapped("", font_size)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if centered else HORIZONTAL_ALIGNMENT_LEFT
	label.size_flags_horizontal = SIZE_EXPAND_FILL
	parent.add_child(label)
	return label


func refresh(quote: BreakthroughQuote, view: Dictionary, read_only: bool) -> void:
	_reward_box.visible = not read_only
	_requirements.visible = not read_only
	_summary.visible = not read_only
	_cycle.text = tr("singularity.transition") % [quote.count, quote.count + 1]
	_reward.text = tr("singularity.reward") % ("+" + UiParts.wallet_number(BigNumber.parse(str(quote.reward)).serialize()))
	_ts.text = "✓ %s  %d/%d" % [tr("singularity.cycle"), quote.ts, quote.required_ts] if quote.ts >= quote.required_ts \
		else "× %s  %d/%d" % [tr("singularity.cycle"), quote.ts, quote.required_ts]
	_essence.text = "%s %s  %s / %s" % ["✓" if quote.fraction >= 1.0 else "×", tr("currency.essence"),
		UiParts.wallet_number(view.economy.essence), UiParts.wallet_number(quote.threshold)]
	_reset.text = tr("singularity.final" if quote.is_final else "singularity.reset")
	_keep.text = tr("singularity.passive" if quote.is_final else "singularity.keep")
	if quote.is_final:
		_keep.text += "\n+%d %s" % [quote.seal_gift, tr("currency.seal")]
	_array.refresh(view.singularity.milestones, quote)
