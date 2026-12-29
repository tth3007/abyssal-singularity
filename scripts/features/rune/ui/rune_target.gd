class_name RuneTarget
extends Button

const HIT_SIZE := Vector2(48, 48)
const VISUAL_RADIUS := 19.0
const GOLD := Color("#f0ce78")
const SELECTED := Color("#f294b4")
const LOCKED := Color("#665a72")

var entry: Dictionary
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
	_portrait.offset_left = -17.5
	_portrait.offset_top = -17.5
	_portrait.offset_right = 17.5
	_portrait.offset_bottom = 17.5
	_seal = SealOverlay.new()
	add_child(_seal)
	_seal.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	resized.connect(queue_redraw)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)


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
	_portrait.modulate = Color.WHITE if unlocked or ready_to_unlock else Color("#b1a3bb")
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
	draw_circle(point, VISUAL_RADIUS, Color("#0c0a13"), true, -1, true)
	draw_arc(point, VISUAL_RADIUS, 0.0, TAU, 40, tint, 1.5, true)
	if _selected:
		draw_arc(point, VISUAL_RADIUS + 2.0, 0.0, TAU, 40, SELECTED, 2.0, true)
		_draw_badge(point + Vector2(16, -15), SELECTED, false)
	if has_focus():
		draw_arc(point, VISUAL_RADIUS - 2.5, 0.0, TAU, 40, Color("#c0a2ef"), 1.4, true)
	if _ready_to_unlock:
		_draw_badge(point + Vector2(16, 15), GOLD, true)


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
