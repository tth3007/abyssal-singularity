class_name MasteryDetail
extends VBoxContainer

var thresholds: Array[Dictionary] = []
var _total: Label
var _milestone_row: HBoxContainer
var _compact := false
var _saved_mastery: Dictionary
var _milestones: Array[Label] = []


func _ready() -> void:
	add_theme_constant_override(&"separation", 0)
	_total = UiParts.wrapped("", 13)
	add_child(_total)
	_milestone_row = UiParts.row(self, 6)
	for threshold: Dictionary in thresholds:
		var milestone := UiParts.label("", 12, true)
		milestone.size_flags_horizontal = SIZE_EXPAND_FILL
		_milestone_row.add_child(milestone)
		_milestones.append(milestone)


func set_compact(compact: bool) -> void:
	if _compact == compact:
		return
	_compact = compact
	for milestone: Label in _milestones:
		milestone.size_flags_horizontal = SIZE_SHRINK_BEGIN if compact else SIZE_EXPAND_FILL
	if compact:
		_total.reparent(_milestone_row)
		_milestone_row.move_child(_total, 0)
	else:
		_total.reparent(self)
		move_child(_total, 0)
	if not _saved_mastery.is_empty():
		_refresh_total()


func refresh(saved_mastery: Dictionary) -> void:
	var total := BigNumber.deserialize(saved_mastery)
	_saved_mastery = saved_mastery
	_refresh_total()
	for index: int in thresholds.size():
		var threshold := thresholds[index]
		var reached := total != null and total.compare(BigNumber.deserialize(threshold)) >= 0
		var amount := UiParts.localized_number(threshold)
		var milestone := _milestones[index]
		milestone.text = "%s %s" % ["✓" if reached else "○", amount]
		milestone.tooltip_text = tr("mastery.reached" if reached else "mastery.remaining") % amount
		milestone.accessibility_name = milestone.tooltip_text


func _refresh_total() -> void:
	var value := UiParts.localized_number(_saved_mastery)
	_total.text = tr("mastery.total_compact" if _compact else "mastery.total") % value
	_total.accessibility_name = tr("mastery.total") % value
	_total.tooltip_text = tr("mastery.help")
	_total.accessibility_description = _total.tooltip_text
