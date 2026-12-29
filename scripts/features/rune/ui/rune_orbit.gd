class_name RuneOrbit
extends Control

signal selected(index: int)

const GOLD := Color("#f0ce78")
const SELECTED := Color("#f294b4")
const LOCKED := Color("#665a72")
const RING := Color("#59466c")
const HIT_SIZE := Vector2(48, 48)
const MINIMUM_HEIGHT := 206.0
# Spread the side targets on the short ellipse without shrinking their hit areas.
const RUNE_ANGLES := [0.0, 32.0, 69.0, 111.0, 148.0, 180.0, 212.0, 249.0, 291.0, 328.0]

var entries: Array[Dictionary] = []
var _states: Dictionary
var _actions: Dictionary
var _selected := 0
var _buttons: Array[Button] = []
var _portraits: Array[RunePortrait] = []
var _colors: Array[Color] = []
var _energy: RuneOrbitEnergy


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	custom_minimum_size.y = MINIMUM_HEIGHT
	size_flags_vertical = SIZE_EXPAND_FILL
	_energy = RuneOrbitEnergy.new()
	add_child(_energy)
	_energy.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var empty := StyleBoxEmpty.new()
	for index: int in entries.size():
		_add_button(index, empty)
	resized.connect(_position_runes)
	_position_runes()


func _add_button(index: int, empty: StyleBoxEmpty) -> void:
	var button := Button.new()
	button.name = entries[index].id
	button.custom_minimum_size = HIT_SIZE
	button.mouse_filter = MOUSE_FILTER_PASS
	for style: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed"]:
		button.add_theme_stylebox_override(style, empty)
	button.pressed.connect(func() -> void: selected.emit(index))
	add_child(button)
	_buttons.append(button)
	var portrait := RunePortrait.new()
	portrait.texture = entries[index].icon
	button.add_child(portrait)
	portrait.position = Vector2(4, 4)
	portrait.size = Vector2(40, 40)
	_portraits.append(portrait)
	_colors.append(entries[index].color)


func refresh(view: Dictionary, current: int) -> void:
	var states: Dictionary = view.runes
	var actions: Dictionary = view.rune_actions
	var producing := PackedByteArray()
	var redraw := _selected != current
	for index: int in _buttons.size():
		var id: String = entries[index].id
		var unlocked: bool = states[id].unlocked
		var ready: bool = actions[id].allowed and not unlocked
		redraw = redraw or _states.is_empty() or _states[id].unlocked != unlocked or (
			not unlocked and _actions[id].allowed != ready
		)
		_refresh_button(index, unlocked, ready, current)
		producing.append(int(unlocked and view.cycle_seconds.get(id, -1.0) >= 0.0))
	_states = states
	_actions = actions
	_selected = current
	_energy.refresh(_colors, producing, view.active and not view.reduced_motion)
	if redraw:
		queue_redraw()


func _refresh_button(index: int, unlocked: bool, ready: bool, current: int) -> void:
	var status := "status.unlocked" if unlocked else ("status.unlock_ready" if ready else "status.locked")
	var label := "%s · %s" % [UiParts.rune_name(entries[index]), tr(status)]
	if index == current:
		label += " · " + tr("orbit.selected")
	_buttons[index].accessibility_name = label
	_buttons[index].tooltip_text = label
	_portraits[index].modulate = Color.WHITE if unlocked or ready else Color("#817388")


func _radius() -> Vector2:
	var vertical := clampf(size.y * 0.5 - 26.0, 0.0, 142.0)
	var horizontal := minf(size.x * 0.5 - 28.0, maxf(vertical, 131.0))
	return Vector2(horizontal, vertical)


func _point(index: int, radius: Vector2) -> Vector2:
	var angle := deg_to_rad(float(RUNE_ANGLES[index]) - 90.0)
	return size * 0.5 + Vector2.from_angle(angle) * radius


func _position_runes() -> void:
	var radius := _radius()
	for index: int in _buttons.size():
		_buttons[index].size = HIT_SIZE
		_buttons[index].position = _point(index, radius) - HIT_SIZE * 0.5
	_energy.set_orbit(radius, PackedFloat32Array(RUNE_ANGLES))
	queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	var radius := _radius()
	if radius.y <= 0.0 or _states.is_empty():
		return
	for scale_factor: float in [1.1, 0.96, 0.71, 0.49, 0.29]:
		_draw_ring(center, radius * scale_factor)
	for index: int in entries.size():
		var point := _point(index, radius)
		draw_line(center.lerp(point, 0.28), point, RING, 1.0, true)
		_draw_rune(index, point)


func _draw_ring(center: Vector2, radius: Vector2) -> void:
	var points := PackedVector2Array()
	for step: int in 73:
		points.append(center + Vector2.from_angle(TAU * step / 72.0) * radius)
	draw_polyline(points, RING, 1.0, true)


func _draw_rune(index: int, point: Vector2) -> void:
	var entry := entries[index]
	var unlocked: bool = _states[entry.id].unlocked
	var available: bool = _actions[entry.id].allowed and not unlocked
	var tint: Color = entry.color if unlocked else (GOLD if available else LOCKED)
	draw_circle(point, 22.0, Color("#0c0a13"), true, -1, true)
	draw_arc(point, 22.0, 0.0, TAU, 40, tint, 1.5, true)
	if index == _selected:
		draw_arc(point, 25.0, 0.0, TAU, 40, SELECTED, 2.0, true)
		_draw_badge(point + Vector2(19, -17), SELECTED, false)
	if available:
		_draw_badge(point + Vector2(19, 17), GOLD, true)
	elif not unlocked:
		ShieldLockBadge.draw_badge(self, point + Vector2(19, 17))


func _draw_badge(point: Vector2, color: Color, plus: bool) -> void:
	draw_circle(point, 7.0, color, true, -1, true)
	var ink := Color("#1b1222")
	if plus:
		draw_line(point - Vector2(3, 0), point + Vector2(3, 0), ink, 2, true)
		draw_line(point - Vector2(0, 3), point + Vector2(0, 3), ink, 2, true)
	else:
		draw_polyline(PackedVector2Array([
			point + Vector2(-3, 0), point + Vector2(-1, 2), point + Vector2(3, -3),
		]), ink, 2, true)
