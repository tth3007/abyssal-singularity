class_name RuneOrbitEnergy
extends Control

const CORE := preload("res://assets/ui/icons/rune_orbit_center.png")
const TRAIL_SEGMENTS := 12
const PARTICLES_PER_RUNE := 2
const TRAVEL_SECONDS := 4.2

var _colors: Array[Color] = []
var _producing := PackedByteArray()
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


func refresh(colors: Array[Color], producing: PackedByteArray, motion: bool, rebirth_ready: bool) -> void:
	if _colors == colors and _producing == producing and _motion == motion and _rebirth_ready == rebirth_ready:
		return
	_colors = colors
	_producing = producing
	_motion = motion
	_rebirth_ready = rebirth_ready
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
	if _rebirth_ready:
		var halo_radius := core_radius + 5.0 + pulse * 2.0
		draw_circle(center, halo_radius + 4.0, Color(1.0, 0.75, 0.28, 0.14), true, -1, true)
		draw_arc(center, halo_radius, 0.0, TAU, 48, Color("#f0ce78"), 1.7, true)
	var diameter := Vector2.ONE * core_radius * 2.0
	draw_texture_rect(CORE, Rect2(center - diameter * 0.5, diameter), false,
		Color(0.93 + pulse * 0.07, 0.9 + pulse * 0.1, 1.0))


func _draw_trail(index: int, center: Vector2, core_radius: float, animating: bool) -> void:
	var angle := deg_to_rad(_angles[index] - 90.0)
	var tint := _colors[index]
	var points := PackedVector2Array()
	for step: int in TRAIL_SEGMENTS + 1:
		points.append(center + _trail_point(angle, float(step) / TRAIL_SEGMENTS, core_radius))
	draw_polyline(points, Color(tint, 0.18), 3.0, true)
	draw_polyline(points, Color(tint, 0.48), 1.0, true)
	if animating:
		for particle: int in PARTICLES_PER_RUNE:
			var phase := fposmod(_elapsed / TRAVEL_SECONDS + index * 0.17 + particle * 0.5, 1.0)
			var point := center + _trail_point(angle, phase, core_radius)
			draw_circle(point, 2.3, tint.lerp(Color.WHITE, 0.3), true, -1, true)


func _trail_point(angle: float, phase: float, core_radius: float) -> Vector2:
	var direction := Vector2.from_angle(angle + sin(phase * PI * 0.5) * 0.36)
	var bend := smoothstep(0.15, 1.0, phase)
	return (direction * (_radius - Vector2(18, 18))).lerp(direction * core_radius, bend)
