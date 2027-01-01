class_name ScrollSwipeRouter
extends Node
## Body-wide swipe arbitration. Preserve ordinary native presses and releases.
## Once a vertical drag is recognized, cancel the pending tap and pan the list.
const DEADZONE := 8.0

var _body: Container
var _excluded: Array[Control]
var _overlays: Array[Control]
var _press: InputEventMouseButton
var _target: ScrollContainer
var _start_scroll := 0
var _dragging := false
var _scope: Control


func configure(body: Container, excluded: Array[Control], overlays: Array[Control]) -> void:
	_body = body
	_excluded = excluded
	_overlays = overlays


func _input(event: InputEvent) -> void:
	if _body == null:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_press = null
			_target = _target_at(event.position)
			if _target == null:
				return
			_press = event.duplicate() as InputEventMouseButton
			_start_scroll = _target.scroll_vertical
			_dragging = false
		elif _press != null:
			if _dragging and is_instance_valid(_scope):
				_scope.propagate_notification(Control.NOTIFICATION_SCROLL_END)
			_press = null
			_target = null
	elif event is InputEventMouseMotion and _press != null:
		if not is_instance_valid(_target) or not _target.is_visible_in_tree():
			_press = null
			return
		if not _dragging and absf(event.position.y - _press.position.y) >= DEADZONE:
			_dragging = true
			# The same notification ScrollContainer uses to cancel BaseButton
			# presses when a finger starts scrolling instead of tapping.
			_scope.propagate_notification(Control.NOTIFICATION_SCROLL_BEGIN)
		if _dragging:
			_target.scroll_vertical = _start_scroll + roundi(_press.position.y - event.position.y)
			get_viewport().set_input_as_handled()


func _target_at(point: Vector2) -> ScrollContainer:
	# Topmost modal/popover owns its input; don't scroll a covered page.
	for overlay: Control in _overlays:
		if overlay.is_visible_in_tree():
			return _find_scroll(overlay, point)
	for child: Node in _body.get_children():
		if child is Control and child not in _excluded and child.is_visible_in_tree():
			var target := _find_scroll(child, point)
			if target != null:
				return target
	return null


func _find_scroll(scope: Control, point: Vector2) -> ScrollContainer:
	if not scope.get_global_rect().has_point(point):
		return null
	var candidates: Array[Node] = scope.find_children("*", "ScrollContainer", true, false)
	if scope is ScrollContainer:
		candidates.push_front(scope)
	# Prefer nested list to its outer page and leave native thumb dragging alone.
	candidates.reverse()
	for candidate: ScrollContainer in candidates:
		if not candidate.is_visible_in_tree() or candidate.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED:
			continue
		var rail := candidate.get_v_scroll_bar()
		if rail.max_value - rail.page <= 1.0:
			continue
		if rail.is_visible_in_tree() and rail.get_global_rect().has_point(point):
			return null
		for input: Node in candidate.find_children("*", "LineEdit", true, false):
			if input.is_visible_in_tree() and candidate.get_global_rect().has_point(point) \
					and input.get_global_rect().has_point(point):
				return null
		_scope = scope
		return candidate
	return null

