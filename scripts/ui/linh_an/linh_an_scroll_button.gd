class_name LinhAnScrollButton
extends Button

## Observe the pointer before GUI dispatch. PASS lets ScrollContainer receive
## touch pan; native pressed alone is not proof that the gesture was a tap.
signal guarded_pressed
const DRAG_DEADZONE := 6.0
var _touch := -1
var _tracking_mouse := false
var _origin := Vector2.ZERO
var _press_scale := Vector2.ONE
var _dragged := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	pressed.connect(_forward_pressed)


func _local(point: Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * point


func _begin(point: Vector2) -> bool:
	if not is_visible_in_tree() or disabled or not Rect2(Vector2.ZERO, size).has_point(_local(point)):
		return false
	_origin = point
	_press_scale = get_global_transform_with_canvas().get_scale().abs()
	_dragged = false
	return true


func _move(point: Vector2) -> void:
	# ScrollContainer moves the button during the gesture. Measure against
	# the original viewport position, not the moving local button origin.
	if ((point - _origin) / _press_scale).length() >= DRAG_DEADZONE:
		_dragged = true


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if _touch < 0 and _begin(event.position):
				_touch = event.index
		elif event.index == _touch:
			_move(event.position)
			if event.canceled:
				_dragged = true
			_touch = -1
	elif event is InputEventScreenDrag and event.index == _touch:
		_move(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		# ScreenTouch is also delivered as a synthetic mouse event. It must
		# not reset the drag latch on release.
		if event.pressed and _touch < 0:
			_tracking_mouse = _begin(event.position)
		elif not event.pressed and _tracking_mouse:
			_move(event.position)
			_tracking_mouse = false
	elif event is InputEventMouseMotion and _tracking_mouse:
		_move(event.position)
	elif event.is_action_pressed("ui_accept") and has_focus():
		_dragged = false


func _forward_pressed() -> void:
	if not disabled and not _dragged:
		guarded_pressed.emit()
