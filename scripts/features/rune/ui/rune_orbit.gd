class_name RuneOrbit
extends Control

signal selected(index: int)
signal rebirth_requested

const NEBULA := preload("res://assets/ui/backgrounds/rune_orbit_nebula.png")
const MINIMUM_HEIGHT := 214.0
const CORE_HIT_SIZE := Vector2(64, 64)
const MAX_RADIUS := 142.0
const ORBIT_PADDING := 28.0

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


func refresh(view: Dictionary, current: int, rebirth_ready: bool, pairs: Array[Vector2i]) -> void:
	var producing := PackedByteArray()
	for index: int in _buttons.size():
		var id: String = entries[index].id
		var state: Dictionary = view.runes[id]
		_buttons[index].refresh(state, view.rune_actions[id], index == current, view.reduced_motion)
		producing.append(int(state.unlocked))
	_core.accessibility_name = tr("action.rebirth")
	_core.tooltip_text = _core.accessibility_name
	_core.visible = rebirth_ready
	_energy.refresh(_colors, producing, view.active and not view.reduced_motion, rebirth_ready, pairs)


func _radius() -> float:
	return clampf(minf(size.x, size.y) * 0.5 - ORBIT_PADDING, 0.0, MAX_RADIUS)


func _position_runes() -> void:
	var radius := _radius()
	var center := size * 0.5
	for index: int in _buttons.size():
		var point := center + RuneOrbitEnergy.radial_direction(index, _buttons.size()) * radius
		_buttons[index].size = RuneTarget.HIT_SIZE
		_buttons[index].position = point - RuneTarget.HIT_SIZE * 0.5
	_core.position = center - CORE_HIT_SIZE * 0.5
	_energy.set_orbit(radius)
	queue_redraw()


func _draw() -> void:
	var artwork_size := size.min(Vector2(342, 342))
	draw_texture_rect(NEBULA, Rect2((size - artwork_size) * 0.5, artwork_size), false)
