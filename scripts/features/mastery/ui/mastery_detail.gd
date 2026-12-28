class_name MasteryDetail
extends VBoxContainer

var thresholds: Array[Dictionary] = []
var _total: Label
var _milestones: Array[Label] = []


func _ready() -> void:
	add_theme_constant_override(&"separation", 3)
	_total = UiParts.wrapped("", 13)
	add_child(_total)
	var row := UiParts.row(self, 8)
	for threshold: Dictionary in thresholds:
		var milestone := UiParts.label("", 12, true)
		milestone.size_flags_horizontal = SIZE_EXPAND_FILL
		row.add_child(milestone)
		_milestones.append(milestone)


func refresh(saved_mastery: Dictionary) -> void:
	var total := BigNumber.deserialize(saved_mastery)
	_total.text = tr("mastery.total") % UiParts.number(saved_mastery)
	_total.tooltip_text = tr("mastery.help")
	_total.accessibility_description = _total.tooltip_text
	for index: int in thresholds.size():
		var threshold := thresholds[index]
		var reached := total != null and total.compare(BigNumber.deserialize(threshold)) >= 0
		var amount := UiParts.number(threshold)
		var milestone := _milestones[index]
		milestone.text = "%s %s" % ["✓" if reached else "○", amount]
		milestone.tooltip_text = tr("mastery.reached" if reached else "mastery.remaining") % amount
		milestone.accessibility_name = milestone.tooltip_text
