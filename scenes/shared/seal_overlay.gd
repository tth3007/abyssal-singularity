class_name SealOverlay
extends Control

enum State { OPEN, SEALED, READY }

const SEALED := Color("#d4bfdc")
const READY := Color("#ffd794")
const INK := Color("#241a32")

var twin := false
var medallion := false
var _state := State.OPEN
var _break_progress := 1.0
var _release: Tween


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func display(state: State, reduced_motion: bool) -> void:
	if _state == state and not (reduced_motion and _break_progress < 1.0):
		return
	if _release != null:
		_release.kill()
	_break_progress = 1.0
	if _state != State.OPEN and state == State.OPEN and not reduced_motion:
		_break_progress = 0.0
		_release = create_tween()
		_release.tween_method(_animate_break, 0.0, 1.0, 0.28)
	_state = state
	queue_redraw()


func _animate_break(progress: float) -> void:
	_break_progress = progress
	queue_redraw()


func _draw() -> void:
	if _state == State.OPEN and _break_progress >= 1.0:
		return
	var center := size * 0.5
	var tint := READY if _state == State.READY else SEALED
	tint.a = 1.0 - (0.85 * _break_progress if _break_progress < 1.0 else 0.0)
	if twin:
		_draw_ring(center - Vector2(13.5, 0), Vector2(12.5, 14.5), tint, 10)
		_draw_ring(center + Vector2(13.5, 0), Vector2(12.5, 14.5), tint, 10)
		_draw_sigil(center, tint)
	else:
		var radius := minf(center.x, center.y) - 4.0
		_draw_ring(center, Vector2.ONE * radius, tint, 16)
		_draw_sigil(center + Vector2.from_angle(PI * 0.25) * (radius + _separation()), tint)


func _draw_ring(center: Vector2, radius: Vector2, tint: Color, links: int) -> void:
	var bounds := radius + Vector2.ONE * _separation()
	var circumference := TAU * (bounds.x + bounds.y) * 0.5
	var half_link := circumference / links * 0.59
	for index: int in links:
		if medallion and index in [3, 4, 5, 12, 13]:
			continue
		var angle := TAU * index / links - PI * 0.5
		var unit := Vector2.from_angle(angle)
		var tangent := (unit.orthogonal() * bounds).angle()
		draw_set_transform(center + unit * bounds, tangent)
		_draw_link(half_link, 0.8 if index % 2 == 0 else 1.75, tint)
	draw_set_transform(Vector2.ZERO)


func _separation() -> float:
	return 7.0 * _break_progress if _break_progress < 1.0 else 0.0


func _draw_link(half_link: float, height: float, tint: Color) -> void:
	var points := PackedVector2Array()
	for index: int in 9:
		var unit := Vector2.from_angle(TAU * index / 8.0)
		points.append(unit * Vector2(half_link, height))
	draw_polyline(points, Color(INK, tint.a), 2.6, true)
	draw_polyline(points, Color(tint.darkened(0.18), tint.a), 1.45, true)
	draw_line(Vector2(-half_link * 0.53, -height), Vector2(half_link * 0.53, -height), tint, 0.85, true)


func _draw_sigil(point: Vector2, tint: Color) -> void:
	var diamond := PackedVector2Array([
		point + Vector2(0, -5.5), point + Vector2(5.5, 0),
		point + Vector2(0, 5.5), point + Vector2(-5.5, 0),
	])
	draw_colored_polygon(diamond, Color(INK, tint.a))
	diamond.append(diamond[0])
	draw_polyline(diamond, tint, 1.2, true)
	draw_polyline(PackedVector2Array([point + Vector2(-2.4, 1.3), point + Vector2(0, -2.2),
		point + Vector2(2.4, 1.3), point + Vector2(-2.4, 1.3)]), tint, 0.95, true)
	draw_line(point + Vector2(0, -2.3), point + Vector2(0, 2.6), tint, 0.95, true)
