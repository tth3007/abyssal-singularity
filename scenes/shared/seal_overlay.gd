class_name SealOverlay
extends Control

enum State { OPEN, SEALED, READY }

const SEALED := Color("#d4bfdc")
const INK := Color("#241a32")

var medallion := false
var wide_panel := false
var _state := State.OPEN
var _break_progress := 1.0
var _release: Tween
var _seal_opacity := 1.0


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func display(state: State, reduced_motion: bool) -> void:
	if _state == state and not (reduced_motion and (_break_progress < 1.0 or _seal_opacity < 1.0)):
		return
	if _release != null:
		_release.kill()
	_break_progress = 1.0
	_seal_opacity = 1.0
	if _state != State.OPEN and state == State.OPEN and not reduced_motion:
		_break_progress = 0.0
		_release = create_tween()
		_release.tween_method(_animate_break, 0.0, 1.0, 0.28)
	elif medallion and _state == State.OPEN and state != State.OPEN and not reduced_motion:
		_set_seal_opacity(0.25)
		_release = create_tween()
		_release.tween_method(_set_seal_opacity, 0.25, 1.0, 0.22)
	_state = state
	queue_redraw()


func _animate_break(progress: float) -> void:
	_break_progress = progress
	queue_redraw()


func _set_seal_opacity(opacity: float) -> void:
	_seal_opacity = opacity
	queue_redraw()


func _draw() -> void:
	if _state == State.OPEN and _break_progress >= 1.0:
		return
	var center := size * 0.5
	var tint := SEALED
	tint.a = _seal_opacity * (1.0 - (0.85 * _break_progress if _break_progress < 1.0 else 0.0))
	var reach := (size * 0.5 - Vector2.ONE * 4.0) * (0.72 if medallion else 0.89)
	var links := tint
	if _state == State.READY:
		links = Color(get_theme_color(&"success", &"ShellTokens"), tint.a)
	for slope: float in [-1.0, 1.0]:
		var extent := Vector2(reach.x, reach.y * slope)
		_draw_chain(center, extent, links)
	_draw_sigil(center, tint)


func _draw_chain(center: Vector2, extent: Vector2, tint: Color) -> void:
	var steps := maxi(5, ceili(extent.length() / 7.0)) if wide_panel else 5
	var half_link := extent.length() / (steps + 1.0)
	var path := extent.normalized()
	for index: int in range(-steps, steps + 1):
		var shift := path * signf(index) * 6.0 * _break_progress if _break_progress < 1.0 else Vector2.ZERO
		draw_set_transform(center + extent * (index / (steps + 0.5)) + shift, extent.angle())
		_draw_link(half_link, 0.75 if index % 2 == 0 else 1.75, tint)
	draw_set_transform(Vector2.ZERO)


func _draw_link(half_link: float, height: float, tint: Color) -> void:
	var points := PackedVector2Array()
	for index: int in 9:
		var unit := Vector2.from_angle(TAU * index / 8.0)
		points.append(unit * Vector2(half_link, height))
	draw_polyline(points, Color(INK, tint.a), 2.6, true)
	draw_polyline(points, Color(tint.darkened(0.18), tint.a), 1.45, true)
	draw_polyline(points.slice(5, 8), Color(tint.lightened(0.16), tint.a), 0.95, true)


func _draw_sigil(point: Vector2, tint: Color) -> void:
	var diamond := PackedVector2Array([
		point + Vector2(0, -5.5), point + Vector2(5.5, 0),
		point + Vector2(0, 5.5), point + Vector2(-5.5, 0),
	])
	draw_colored_polygon(diamond, Color(Color("#4e246c"), tint.a))
	diamond.append(diamond[0])
	draw_polyline(diamond, tint, 1.0, true)
	draw_circle(point, 1.7, Color(Color("#c083ed"), tint.a), true, -1, true)
