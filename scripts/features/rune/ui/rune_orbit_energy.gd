class_name RuneOrbitEnergy
extends Control

const CORE := preload("res://assets/ui/concept/core.png")
const AWAKE_CORE := preload("res://assets/ui/icons/abyss_core_awakening.png")
const TRAIL_SEGMENTS := 12
const TRAVEL_SECONDS := 4.2
const PAIR_SEGMENTS := 24
const HIGHLIGHT_SEGMENTS := 4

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
		_draw_crossing(center, pair, animating)
	var core_size := Vector2(2.55, 2.26) * core_radius
	var artwork := AWAKE_CORE if _rebirth_ready else CORE
	if _rebirth_ready:
		var halo := core_radius * 1.17
		draw_circle(center, halo, Color(0.72, 0.24, 1.0, 0.23 + pulse * 0.14), true, -1, true)
		draw_arc(center, halo, 0, TAU, 50, Color(0.88, 0.68, 1.0, 0.64), 1.5, true)
		core_size = Vector2.ONE * core_radius * 2.45
	draw_texture_rect(artwork, Rect2(center - core_size * 0.5, core_size), false,
		Color(1.0, 0.92 + pulse * 0.08, 1.0))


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
			var wave := (sin(along * PI) * 2.5 + sin(along * TAU - phase + strand * PI)) * sin(along * PI)
			points.append(start.lerp(end, along) + transverse * wave)
		draw_polyline(points, Color(tint, 0.37), 6.0, true)
		draw_polyline(points, Color(tint.lightened(0.48), 0.86), 1.2, true)


func _rune_offset(index: int) -> Vector2:
	return radial_direction(index, _producing.size()) * _radius


func _draw_crossing(center: Vector2, pair: Vector2i, animating: bool) -> void:
	var first := center + _rune_offset(pair.x)
	var second := center + _rune_offset(pair.y)
	var chord := second - first
	var direction := chord.normalized()
	var edge := _portrait_radius + 1.0
	var start := first + direction * edge
	var end := second - direction * edge
	var transverse := direction.orthogonal() * clampf(chord.length() * 0.19, 9.0, 21.0)
	var phase := _elapsed / TRAVEL_SECONDS if animating else -1.0
	_draw_strand(start, end, transverse, _colors[pair.x], phase)
	_draw_strand(end, start, transverse, _colors[pair.y], fposmod(phase + 0.5, 1.0) if animating else -1.0)


func _draw_strand(start: Vector2, end: Vector2, transverse: Vector2, tint: Color, phase: float) -> void:
	var points := PackedVector2Array()
	for step: int in PAIR_SEGMENTS + 1:
		var along := float(step) / PAIR_SEGMENTS
		points.append(start.lerp(end, along) + transverse * sin(TAU * along))
	draw_polyline(points, Color(tint, 0.30), 5.0, true)
	draw_polyline(points, tint.lightened(0.40), 1.35, true)
	if phase >= 0.0:
		var head := roundi(phase * PAIR_SEGMENTS)
		var tail := maxi(0, head - HIGHLIGHT_SEGMENTS)
		if head > tail:
			draw_polyline(points.slice(tail, head + 1), tint.lightened(0.75), 2.2, true)


static func radial_direction(index: int, count: int) -> Vector2:
	return Vector2.from_angle(-PI * 0.5 + TAU * float(index) / count)
