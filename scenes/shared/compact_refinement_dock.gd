class_name CompactRefinementDock
extends MarginContainer
## Reparent the original action; no second button, quote or transaction.

var _action: Button
var _origin: Container
var _index: int


func configure(action: Button) -> void:
	_action = action
	_origin = action.get_parent()
	_index = action.get_index()
	add_theme_constant_override(&"margin_top", 2)
	add_theme_constant_override(&"margin_bottom", 2)
	mouse_filter = MOUSE_FILTER_PASS
	hide()


func update(pinned: bool) -> void:
	if _action == null:
		return
	var target: Container = self if pinned else _origin
	if _action.get_parent() != target:
		_action.reparent(target, false)
		if not pinned:
			_origin.move_child(_action, _index)
	visible = pinned
