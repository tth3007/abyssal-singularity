class_name RuneOrbit
extends Control

signal selected(index: int)

const GOLD := Color("#f0ce78")
const SELECTED := Color("#f294b4")
const LOCKED := Color("#665a72")
const RING := Color("#59466c")
const HIT_SIZE := Vector2(48, 48)

var entries: Array[Dictionary] = []
var _states: Dictionary
var _actions: Dictionary
var _selected := 0
var _buttons: Array[Button] = []


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	var empty := StyleBoxEmpty.new()
	for index: int in entries.size():
		var button := Button.new()
		button.name = entries[index].id
		button.icon = entries[index].icon
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.mouse_filter = MOUSE_FILTER_PASS
		button.expand_icon = true
		button.add_theme_constant_override(&"icon_max_width", 38)
		for style: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed"]:
			button.add_theme_stylebox_override(style, empty)
		button.pressed.connect(func() -> void: selected.emit(index))
		add_child(button)
		_buttons.append(button)
	resized.connect(_position_runes)
	_position_runes()


func refresh(states: Dictionary, actions: Dictionary, current: int) -> void:
	_states = states
	_actions = actions
	_selected = current
	for index: int in _buttons.size():
		var entry := entries[index]
		var unlocked: bool = states[entry.id].unlocked
		var ready: bool = actions[entry.id].allowed and not unlocked
		var status := "status.unlocked" if unlocked else ("status.unlock_ready" if ready else "status.locked")
		var label := "%s · %s" % [UiParts.rune_name(entry), tr(status)]
		if index == current:
			label += " · " + tr("orbit.selected")
		_buttons[index].accessibility_name = label
		_buttons[index].tooltip_text = label
		_buttons[index].modulate = Color.WHITE if unlocked or ready else Color("#70677b")
	queue_redraw()


func _radius() -> float:
	return minf(size.x, size.y) * 0.5 - 26.0


func _point(index: int) -> Vector2:
	var angle := TAU * float(index) / entries.size() - PI / 2.0
	return size * 0.5 + Vector2.from_angle(angle) * _radius()


func _position_runes() -> void:
	custom_minimum_size.y = clampf(size.x * 0.83, 248.0, 310.0)
	for index: int in _buttons.size():
		_buttons[index].size = HIT_SIZE
		_buttons[index].position = _point(index) - HIT_SIZE * 0.5
	queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	var radius := _radius()
	if radius < 28.0 or _states.is_empty():
		return
	draw_circle(center, radius + 16.0, Color("#141021"), true, -1, true)
	for ring: float in [radius + 10.0, radius - 4.0, radius * 0.63, radius * 0.40, radius * 0.30]:
		draw_arc(center, ring, 0.0, TAU, 96, RING, 1.0, true)
	for index: int in entries.size():
		var point := _point(index)
		draw_line(center.lerp(point, 0.4), point, RING, 1.0, true)
		_draw_rune(index, point)
	var core := PackedVector2Array([center + Vector2(0, -21), center + Vector2(12, 0),
		center + Vector2(0, 21), center + Vector2(-12, 0)])
	draw_colored_polygon(core, Color("#b68ae8"))
	draw_line(core[0], core[2], Color("#f1eaf8"), 1.0, true)


func _draw_rune(index: int, point: Vector2) -> void:
	var entry := entries[index]
	var unlocked: bool = _states[entry.id].unlocked
	var available: bool = _actions[entry.id].allowed and not unlocked
	var tint: Color = entry.color if unlocked else (GOLD if available else LOCKED)
	draw_circle(point, 23.0, Color("#0c0a13"), true, -1, true)
	draw_arc(point, 23.0, 0.0, TAU, 40, tint, 1.5, true)
	if index == _selected:
		draw_arc(point, 25.5, 0.0, TAU, 40, SELECTED, 2.0, true)
		_draw_badge(point + Vector2(19, -17), SELECTED, "check")
	if not unlocked:
		_draw_badge(point + Vector2(19, 17), tint, "plus" if available else "lock")


func _draw_badge(point: Vector2, color: Color, kind: String) -> void:
	draw_circle(point, 7.5, color, true, -1, true)
	var ink := Color("#1b1222")
	match kind:
		"check":
			draw_line(point + Vector2(-3, 0), point + Vector2(-1, 2), ink, 2, true)
			draw_line(point + Vector2(-1, 2), point + Vector2(3, -3), ink, 2, true)
		"plus":
			draw_line(point - Vector2(3, 0), point + Vector2(3, 0), ink, 2, true)
			draw_line(point - Vector2(0, 3), point + Vector2(0, 3), ink, 2, true)
		"lock":
			draw_arc(point - Vector2(0, 1), 2.5, PI, TAU, 10, ink, 1.5, true)
			draw_rect(Rect2(point - Vector2(3, 1), Vector2(6, 5)), ink)
