class_name RuneOrbit
extends Control

signal selected(index: int)
signal rebirth_requested

const NEBULA := preload("res://assets/ui/backgrounds/rune_orbit_nebula.png")
const MINIMUM_HEIGHT := 206.0
const CORE_HIT_SIZE := Vector2(64, 64)
# Spread the side targets on the short ellipse without shrinking their hit areas.
const RUNE_ANGLES := [0.0, 32.0, 69.0, 111.0, 148.0, 180.0, 212.0, 249.0, 291.0, 328.0]

var entries: Array[Dictionary] = []
var _buttons: Array[RuneTarget] = []
var _colors: Array[Color] = []
var _energy: RuneOrbitEnergy
var _core: Button


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	custom_minimum_size.y = MINIMUM_HEIGHT
	size_flags_vertical = SIZE_EXPAND_FILL
	_energy = RuneOrbitEnergy.new()
	add_child(_energy)
	_energy.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_core = UiParts.button("")
	_core.name = "RebirthCore"
	_core.theme_type_variation = &"RuneCoreAction"
	_core.custom_minimum_size = CORE_HIT_SIZE
	var empty := StyleBoxEmpty.new()
	for style: StringName in [&"normal", &"hover", &"pressed", &"disabled"]:
		_core.add_theme_stylebox_override(style, empty)
	_core.pressed.connect(func() -> void: rebirth_requested.emit())
	add_child(_core)
	_core.hide()
	for index: int in entries.size():
		var target := RuneTarget.new()
		target.entry = entries[index]
		target.pressed.connect(func() -> void: selected.emit(index))
		add_child(target)
		_buttons.append(target)
		_colors.append(entries[index].color)
	resized.connect(_position_runes)
	_position_runes()


func refresh(view: Dictionary, current: int, rebirth_ready: bool) -> void:
	var producing := PackedByteArray()
	for index: int in _buttons.size():
		var id: String = entries[index].id
		var state: Dictionary = view.runes[id]
		_buttons[index].refresh(state, view.rune_actions[id], index == current)
		producing.append(int(state.unlocked and view.cycle_seconds.get(id, -1.0) >= 0.0))
	_core.accessibility_name = tr("action.rebirth")
	_core.tooltip_text = _core.accessibility_name
	_core.visible = rebirth_ready
	_energy.refresh(_colors, producing, view.active and not view.reduced_motion, rebirth_ready)


func _radius() -> Vector2:
	var vertical := clampf(size.y * 0.5 - 26.0, 0.0, 142.0)
	var horizontal := minf(size.x * 0.5 - 28.0, maxf(vertical, 131.0))
	return Vector2(horizontal, vertical)


func _position_runes() -> void:
	var radius := _radius()
	var center := size * 0.5
	for index: int in _buttons.size():
		var angle := deg_to_rad(float(RUNE_ANGLES[index]) - 90.0)
		var point := center + Vector2.from_angle(angle) * radius
		_buttons[index].size = RuneTarget.HIT_SIZE
		_buttons[index].position = point - RuneTarget.HIT_SIZE * 0.5
	_core.position = center - CORE_HIT_SIZE * 0.5
	_energy.set_orbit(radius, PackedFloat32Array(RUNE_ANGLES))
	queue_redraw()


func _draw() -> void:
	var artwork_size := size.min(Vector2(342, 342))
	draw_texture_rect(NEBULA, Rect2((size - artwork_size) * 0.5, artwork_size), false)
