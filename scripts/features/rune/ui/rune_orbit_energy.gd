class_name RuneOrbitEnergy
extends Control

const CORE := preload("res://assets/ui/icons/rune_orbit_center.png")
const AWAKENED := preload("res://assets/ui/icons/abyss_core_awakening.png")
const TRAIL_SEGMENTS := 12
const TRAVEL_SECONDS := 4.2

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
	_portrait_radius = portrait_radius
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
	if _radius <= 0.0:
		return
	var center := size * 0.5
	var core_radius := clampf(_radius * 0.34, 23.0, 48.0)
	var animating := is_processing() and not get_tree().paused
	var pulse := 0.5
	if animating:
		pulse += sin(TAU * _elapsed / TRAVEL_SECONDS) * 0.5
	for index: int in _producing.size():
		if _producing[index] != 0:
			_draw_trail(index, center, core_radius, animating)
	for pair: Vector2i in _pairs:
		_draw_crossing(center, pair)
	if _rebirth_ready:
		var halo_radius := core_radius + 5.0 + pulse * 2.0
		draw_circle(center, halo_radius + 4.0, Color(0.67, 0.55, 1.0, 0.16), true, -1, true)
	var diameter := Vector2.ONE * core_radius * (2.4 if _rebirth_ready else 2.15)
	draw_texture_rect(AWAKENED if _rebirth_ready else CORE, Rect2(center - diameter * 0.5, diameter), false,
		Color(0.98, 0.91 + pulse * 0.09, 1.0))
	_draw_core_ring(center, core_radius)


func _draw_core_ring(center: Vector2, radius: float) -> void:
	var dust := PackedVector2Array()
	for sample: int in 27:
		var angle := PI * float(sample) / 26.0
		var oval := Vector2.from_angle(angle) * Vector2(radius * 1.14, radius * 0.31)
		dust.append(center + oval.rotated(-0.29))
	draw_polyline(dust, Color("#6630cc"), 4.3, true)
	draw_polyline(dust, Color("#c689ff"), 1.4, true)


func _draw_trail(index: int, center: Vector2, core_radius: float, animating: bool) -> void:
	var offset := _rune_offset(index)
	var direction := offset.normalized()
	var start := center + offset - direction * (_portrait_radius + 1.0)
	var end := center + direction * (core_radius * 0.83)
	var tint := _colors[index]
	var phase := TAU * _elapsed / TRAVEL_SECONDS if animating else 0.0
	var transverse := direction.orthogonal() * 3.4
	for strand: int in 2:
		var points := PackedVector2Array()
		for step: int in TRAIL_SEGMENTS + 1:
			var along := float(step) / TRAIL_SEGMENTS
			var wave := sin(along * TAU * 1.5 - phase + strand * PI) * sin(along * PI)
			points.append(start.lerp(end, along) + transverse * wave)
		draw_polyline(points, Color(tint, 0.28), 4.5, true)
		draw_polyline(points, Color(tint.lightened(0.48), 0.86), 1.2, true)


func _rune_offset(index: int) -> Vector2:
	return radial_direction(index, _producing.size()) * _radius


func _draw_crossing(center: Vector2, pair: Vector2i) -> void:
	var first := center + _rune_offset(pair.x)
	var second := center + _rune_offset(pair.y)
	var direction := (second - first).normalized()
	var start := first + direction * (_portrait_radius + 1.0)
	var end := second - direction * (_portrait_radius + 1.0)
	var transverse := direction.orthogonal() * clampf(start.distance_to(end) * 0.21, 3.0, 8.0)
	_draw_strand(start, end, transverse, _colors[pair.x])
	_draw_strand(end, start, transverse, _colors[pair.y])


func _draw_strand(start: Vector2, end: Vector2, transverse: Vector2, tint: Color) -> void:
	var points := PackedVector2Array()
	for step: int in TRAIL_SEGMENTS + 1:
		points.append(_strand_point(start, end, transverse, float(step) / TRAIL_SEGMENTS))
	draw_polyline(points, Color(tint, 0.28), 3.5, true)
	draw_polyline(points, tint.lightened(0.18), 1.35, true)

func _strand_point(start: Vector2, end: Vector2, transverse: Vector2, phase: float) -> Vector2:
	return start.lerp(end, phase) + transverse * cos(PI * phase)


static func radial_direction(index: int, count: int) -> Vector2:
	return Vector2.from_angle(-PI * 0.5 + TAU * float(index) / count)
