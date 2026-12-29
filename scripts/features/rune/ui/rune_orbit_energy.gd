class_name RuneOrbitEnergy
extends Control

const CORE := preload("res://assets/ui/icons/rune_orbit_center.png")
const AWAKENED := preload("res://assets/ui/icons/abyss_core_awakening.png")
const TRAIL_SEGMENTS := 12
const PARTICLES_PER_RUNE := 2
const TRAVEL_SECONDS := 4.2

var _colors: Array[Color] = []
var _producing := PackedByteArray()
var _pairs: Array[Vector2i] = []
var _radius := Vector2.ZERO
var _angles := PackedFloat32Array()
var _elapsed := 0.0
var _motion := false
var _paused := false
var _rebirth_ready := false


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	visibility_changed.connect(_update_processing)
	set_process(false)


func set_orbit(radius: Vector2, angles: PackedFloat32Array) -> void:
	_radius = radius
	_angles = angles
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
	_elapsed = fposmod(_elapsed + delta, TRAVEL_SECONDS)
	queue_redraw()


func _draw() -> void:
	if _radius.y <= 0.0:
		return
	var center := size * 0.5
	var core_radius := clampf(_radius.y * 0.29, 22.0, 32.0)
	var animating := is_processing() and not get_tree().paused
	var pulse := 0.5
	if animating:
		pulse += sin(TAU * _elapsed / TRAVEL_SECONDS) * 0.5
	draw_circle(center, core_radius + 4.0 + pulse * 2, Color(0.49, 0.28, 0.8, 0.13), true, -1, true)
	for index: int in _producing.size():
		if _producing[index] != 0:
			_draw_trail(index, center, core_radius, animating)
	for pair: Vector2i in _pairs:
		_draw_crossing(center, pair, animating)
	if _rebirth_ready:
		var halo_radius := core_radius + 5.0 + pulse * 2.0
		draw_circle(center, halo_radius + 4.0, Color(0.67, 0.55, 1.0, 0.16), true, -1, true)
	var diameter := Vector2.ONE * core_radius * (2.55 if _rebirth_ready else 2.0)
	draw_texture_rect(AWAKENED if _rebirth_ready else CORE, Rect2(center - diameter * 0.5, diameter), false,
		Color(0.93 + pulse * 0.07, 0.9 + pulse * 0.1, 1.0))


func _draw_trail(index: int, center: Vector2, core_radius: float, animating: bool) -> void:
	var offset := _rune_offset(index)
	var direction := offset.normalized()
	var start := center + offset - direction * 23.0
	var end := center + direction * (core_radius + 5.0)
	var tint := _colors[index]
	draw_line(start, end, Color(tint, 0.17), 3.0, true)
	draw_line(start, end, Color(tint, 0.58), 1.0, true)
	if animating:
		for particle: int in PARTICLES_PER_RUNE:
			var phase := fposmod(_elapsed / TRAVEL_SECONDS + index * 0.17 + particle * 0.5, 1.0)
			draw_circle(start.lerp(end, phase), 1.8, tint.lightened(0.28), true, -1, true)


func _rune_offset(index: int) -> Vector2:
	return Vector2.from_angle(deg_to_rad(_angles[index] - 90.0)) * _radius


func _draw_crossing(center: Vector2, pair: Vector2i, animating: bool) -> void:
	var first := center + _rune_offset(pair.x)
	var second := center + _rune_offset(pair.y)
	var direction := (second - first).normalized()
	var start := first + direction * 20.5
	var end := second - direction * 20.5
	var transverse := direction.orthogonal() * clampf(start.distance_to(end) * 0.21, 3.0, 8.0)
	_draw_strand(start, end, transverse, _colors[pair.x], animating)
	_draw_strand(end, start, transverse, _colors[pair.y], animating)


func _draw_strand(start: Vector2, end: Vector2, transverse: Vector2, tint: Color, animating: bool) -> void:
	var points := PackedVector2Array()
	for step: int in TRAIL_SEGMENTS + 1:
		points.append(_strand_point(start, end, transverse, float(step) / TRAIL_SEGMENTS))
	draw_polyline(points, Color(tint, 0.28), 3.5, true)
	draw_polyline(points, tint.lightened(0.18), 1.35, true)
	if animating:
		draw_circle(_strand_point(start, end, transverse, _elapsed / TRAVEL_SECONDS),
			1.6, tint.lightened(0.4), true, -1, true)


func _strand_point(start: Vector2, end: Vector2, transverse: Vector2, phase: float) -> Vector2:
	return start.lerp(end, phase) + transverse * cos(PI * phase)
