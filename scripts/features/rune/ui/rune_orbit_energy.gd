class_name RuneOrbitEnergy
extends Control

const CORE := preload("res://assets/ui/concept/core.png")
const TRAIL_SEGMENTS := 12
const FLOW_SECONDS := 4.2
const PAIR_SEGMENTS := 42
# Normalized strokes stay inside the approved crystal's central facets at every orbit size.
const CORE_FISSURES := [
	[Vector2(0.54, 0.23), Vector2(0.51, 0.34), Vector2(0.57, 0.43),
		Vector2(0.44, 0.51), Vector2(0.49, 0.59), Vector2(0.45, 0.67)],
	[Vector2(0.57, 0.43), Vector2(0.63, 0.46), Vector2(0.65, 0.54)],
	[Vector2(0.44, 0.51), Vector2(0.39, 0.48), Vector2(0.36, 0.54)],
]

var _colors: Array[Color] = []
var _producing := PackedByteArray()
var _pairs: Array[Vector2i] = []
var _radius := 0.0
var _portrait_radius := 0.0
var _elapsed := 0.0
var _motion := false
var _paused := false
var _rebirth_ready := false


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	visibility_changed.connect(_update_processing)
	set_process(false)


func set_orbit(radius: float, portrait_radius: float) -> void:
	_radius = radius
	_portrait_radius = portrait_radius * get_theme_constant(&"orbit_art_percent", &"ShellTokens") / 100.0
	queue_redraw()


func refresh(colors: Array[Color], producing: PackedByteArray, motion: bool, rebirth_ready: bool, pairs: Array[Vector2i]) -> void:
	if _colors == colors and _producing == producing and _motion == motion and _rebirth_ready == rebirth_ready and _pairs == pairs:
		return
	_colors = colors
	_producing = producing
	_motion = motion
	_rebirth_ready = rebirth_ready
	_pairs = pairs
	_update_processing()
	queue_redraw()


func _update_processing() -> void:
	set_process(is_visible_in_tree() and _motion and not _paused and _producing.has(1))


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_RESUMED:
		_paused = what == NOTIFICATION_APPLICATION_PAUSED
		if is_node_ready():
			_update_processing()
			queue_redraw()


func _process(delta: float) -> void:
	_elapsed = fposmod(_elapsed + delta, FLOW_SECONDS)
	queue_redraw()


func _draw() -> void:
	if _radius <= 0.0:
		return
	var center := size * 0.5
	var core_radius := clampf(_radius * 0.34, 23.0, 48.0)
	var animating := is_processing() and not get_tree().paused
	var pulse := 0.5
	if animating:
		pulse += sin(TAU * _elapsed / FLOW_SECONDS) * 0.5
	for index: int in _producing.size():
		if _producing[index] != 0:
			_draw_trail(index, center, core_radius, animating)
	for pair: Vector2i in _pairs:
		_draw_crossing(center, pair)
	var core_size := Vector2(2.55, 2.26) * core_radius
	var illumination := Color(1.0, 0.92 + pulse * 0.08, 1.0)
	if _rebirth_ready:
		core_size *= 1.13
		illumination = Color(1.12 + pulse * 0.06, 1.02 + pulse * 0.05, 1.18 + pulse * 0.07)
	var core_rect := Rect2(center - core_size * 0.5, core_size)
	draw_texture_rect(CORE, core_rect, false, illumination)
	var strength := _core_fissure_strength(pulse)
	if strength > 0.0:
		_draw_core_fissures(core_rect, strength)


func _core_fissure_strength(pulse: float) -> float:
	return 0.65 + pulse * 0.13 if _rebirth_ready else 0.0


func _draw_core_fissures(core_rect: Rect2, strength: float) -> void:
	for branch: Array in CORE_FISSURES:
		var points := PackedVector2Array()
		for point: Vector2 in branch:
			points.append(core_rect.position + point * core_rect.size)
		draw_polyline(points, Color(0.55, 0.18, 1.0, strength * 0.34), 5.0, true)
		draw_polyline(points, Color(0.27, 0.06, 0.51, 0.88), 2.7, true)
		draw_polyline(points, Color(0.93, 0.73, 1.0, strength), 1.15, true)


func _draw_trail(index: int, center: Vector2, core_radius: float, animating: bool) -> void:
	var offset := _rune_offset(index)
	var direction := offset.normalized()
	var start := center + offset - direction * (_portrait_radius + 1.0)
	var end := center + direction * (core_radius * 0.57)
	var tint := _colors[index]
	var phase := TAU * _elapsed / FLOW_SECONDS if animating else 0.0
	var bend := direction.orthogonal() * clampf(start.distance_to(end) * 0.13, 2.5, 8.0)
	var points := PackedVector2Array()
	for step: int in TRAIL_SEGMENTS + 1:
		var along := float(step) / TRAIL_SEGMENTS
		var wave := sin(PI * along) * sin(PI * along + 0.55 * sin(phase))
		points.append(start.lerp(end, along) + bend * wave)
	_draw_tube(points, tint, 4.0)

func _rune_offset(index: int) -> Vector2:
	return radial_direction(index, _producing.size()) * _radius


func _draw_crossing(center: Vector2, pair: Vector2i) -> void:
	var first := center + _rune_offset(pair.x)
	var second := center + _rune_offset(pair.y)
	var chord := second - first
	var direction := chord.normalized()
	var edge := _portrait_radius + 1.0
	var start := first + direction * edge
	var end := second - direction * edge
	var span := start.distance_to(end)
	var transverse := direction.orthogonal() * clampf(span * 0.15, 3.0, 12.0)
	var turns := clampi(roundi(span / 30.0), 2, 5)
	_draw_strand(start, end, transverse, turns, _colors[pair.x])
	_draw_strand(start, end, -transverse, turns, _colors[pair.y])


func _draw_strand(start: Vector2, end: Vector2, transverse: Vector2, turns: int,
		tint: Color) -> void:
	var points := PackedVector2Array()
	for step: int in PAIR_SEGMENTS + 1:
		var along := float(step) / PAIR_SEGMENTS
		var taper := clampf(minf(along, 1.0 - along) * 10.0, 0.0, 1.0)
		points.append(start.lerp(end, along) + transverse * sin(TAU * turns * along) * taper)
	_draw_tube(points, tint, 3.0)


func _draw_tube(points: PackedVector2Array, tint: Color, width: float) -> void:
	draw_polyline(points, tint.darkened(0.57), width, true)
	draw_polyline(points, tint, width * 0.7, true)
	draw_polyline(points, tint.lightened(0.30), width * 0.34, true)


static func radial_direction(index: int, count: int) -> Vector2:
	return Vector2.from_angle(-PI * 0.5 + TAU * float(index) / count)
