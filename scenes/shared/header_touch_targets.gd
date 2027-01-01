class_name HeaderTouchTargets
extends Node
## Give passive header gutters to the nearest control, without growing the art
## or creating ambiguous/overlapping actions. Native button rectangles win.
const SLOP := 6.0
var _header: Control
var _buttons: Array[Button] = []
var guard: Callable
var _pressed: Button
var _start := Vector2.ZERO


func configure(header: Control, buttons: Array[Button]) -> void:
	_header = header
	_buttons = buttons


func target_at(point: Vector2) -> Button:
	if not _header.is_visible_in_tree() or not _header.get_global_rect().grow(2.0).has_point(point):
		return null
	var best: Button
	var distance := INF
	for button: Button in _buttons:
		if not button.is_visible_in_tree():
			continue
		var rect := button.get_global_rect()
		if rect.has_point(point):
			return null # Native button handles this, including disabled state.
		if button.disabled or not rect.grow(SLOP).has_point(point):
			continue
		var nearest := point.clamp(rect.position, rect.end)
		var gap := point.distance_squared_to(nearest)
		if gap < distance:
			best = button
			distance = gap
	return best


func _input(event: InputEvent) -> void:
	if guard.is_valid() and not guard.call():
		_pressed = null
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_pressed = target_at(event.position)
			_start = event.position
			if _pressed != null:
				get_viewport().set_input_as_handled()
		elif _pressed != null:
			var target := _pressed
			_pressed = null
			if is_instance_valid(target) and not target.disabled and target.is_visible_in_tree() and target_at(event.position) == target:
				target.pressed.emit()
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _pressed != null and event.position.distance_to(_start) > 8.0:
		_pressed = null
