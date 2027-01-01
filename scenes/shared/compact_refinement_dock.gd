class_name CompactRefinementDock
extends PanelContainer
## Reparent the original action; no second button, quote or transaction.

var _action: Button
var _origin: Container
var _index: int
var _slot: MarginContainer


func configure(action: Button) -> void:
	_action = action
	_origin = action.get_parent()
	_index = action.get_index()
	theme_type_variation = &"ProgressionPanel"
	_slot = UiParts.compact_inset(self, Vector2(8, 5))
	hide()


func update(pinned: bool) -> void:
	if _slot == null:
		return
	var target: Container = _slot if pinned else _origin
	if _action.get_parent() != target:
		_action.reparent(target, false)
		if not pinned:
			_origin.move_child(_action, _index)
	visible = pinned
