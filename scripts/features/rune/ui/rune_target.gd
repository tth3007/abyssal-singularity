class_name RuneTarget
extends Button

const HIT_SIZE := Vector2(48, 48)

const GOLD := Color("#f0ce78")
const SELECTED := Color("#ffdbed")
const LOCKED := Color("#665a72")

var entry: Dictionary
var _visual_radius := 18.0
var _portrait: RunePortrait
var _seal: SealOverlay
var _unlocked := false
var _ready_to_unlock := false
var _selected := false


func _ready() -> void:
	name = entry.id
	custom_minimum_size = HIT_SIZE
	var empty := StyleBoxEmpty.new()
	for style: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus"]:
		add_theme_stylebox_override(style, empty)
	_portrait = RunePortrait.new()
	_portrait.texture = entry.icon
	add_child(_portrait)
	_portrait.set_anchors_and_offsets_preset(PRESET_CENTER)
	_seal = SealOverlay.new()
	_seal.medallion = true
	add_child(_seal)
	_seal.set_anchors_and_offsets_preset(PRESET_CENTER)
	set_medallion_size(_visual_radius)
	resized.connect(queue_redraw)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)


func set_medallion_size(radius: float) -> void:
	_visual_radius = radius
	var hit_side := maxf(HIT_SIZE.x, 2.0 * (radius + 3.0))
	size = Vector2.ONE * hit_side
	_set_insets(_portrait, radius - 2.0)
	_set_insets(_seal, hit_side * 0.5 - 0.5)
	queue_redraw()


func _set_insets(control: Control, radius: float) -> void:
	control.offset_left = -radius
	control.offset_top = -radius
	control.offset_right = radius
	control.offset_bottom = radius


func refresh(state: Dictionary, action: Dictionary, selected: bool, reduced_motion: bool) -> void:
	var unlocked: bool = state.unlocked
	var ready_to_unlock: bool = action.allowed and not unlocked
	if unlocked != _unlocked or ready_to_unlock != _ready_to_unlock or selected != _selected:
		_unlocked = unlocked
		_ready_to_unlock = ready_to_unlock
		_selected = selected
		queue_redraw()
	var seal := SealOverlay.State.OPEN if unlocked else SealOverlay.State.SEALED
	if ready_to_unlock:
		seal = SealOverlay.State.READY
	_seal.display(seal, reduced_motion)
	_portrait.modulate = Color.WHITE if unlocked or ready_to_unlock else Color("#c7b9d1")
	var status := "status.unlocked" if unlocked else (
		"status.unlock_ready" if ready_to_unlock else "status.sealed"
	)
	var label := "%s · %s" % [UiParts.rune_name(entry), tr(status)]
	if selected:
		label += " · " + tr("orbit.selected")
	accessibility_name = label
	tooltip_text = label


func _has_point(point: Vector2) -> bool:
	return point.distance_squared_to(size * 0.5) <= size.x * size.x * 0.25


func _draw() -> void:
	var point := size * 0.5
	var tint: Color = entry.color if _unlocked else (GOLD if _ready_to_unlock else LOCKED)
	draw_circle(point, _visual_radius + 2.0, Color(tint, 0.25), true, -1, true)
	draw_circle(point, _visual_radius, Color("#10091a"), true, -1, true)
	var trim := Vector2.ONE * (_visual_radius + 2.0) * 2.0
	draw_texture_rect(RunePortrait.FRAME, Rect2(point - trim * 0.5, trim), false,
		tint.lightened(0.55) if _unlocked or _ready_to_unlock else Color("#eee3ff"))
	draw_arc(point, _visual_radius - 2.2, 0.0, TAU, 56, tint.lightened(0.18), 2.3, true)
	if _unlocked:
		draw_arc(point, _visual_radius + 1.0, 0.0, TAU, 56, Color(tint, 0.76), 2.2, true)
	if _selected:
		draw_arc(point, _visual_radius + 2.0, 0.0, TAU, 40, SELECTED, 2.0, true)
		_draw_badge(point + Vector2(0.64, -0.66) * _visual_radius, SELECTED, false)
	if has_focus():
		draw_arc(point, _visual_radius - 3.5, 0.0, TAU, 40, Color("#c0a2ef"), 1.4, true)
	if _ready_to_unlock:
		_draw_badge(point + Vector2(0.62, 0.63) * _visual_radius, GOLD, true)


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
