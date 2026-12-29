class_name RuneTarget
extends Button

const HIT_SIZE := Vector2(48, 48)
const GOLD := Color("#f0ce78")
const SELECTED := Color("#f294b4")
const LOCKED := Color("#665a72")

var entry: Dictionary
var _portrait: RunePortrait
var _lock: ShieldLockBadge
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
	_portrait.offset_left = -20.0
	_portrait.offset_top = -20.0
	_portrait.offset_right = 20.0
	_portrait.offset_bottom = 20.0
	_lock = ShieldLockBadge.new()
	_lock.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_lock)
	_lock.set_anchors_and_offsets_preset(PRESET_CENTER)
	_lock.offset_left = 8.0
	_lock.offset_top = 6.0
	_lock.offset_right = 24.0
	_lock.offset_bottom = 24.0
	resized.connect(queue_redraw)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)


func refresh(state: Dictionary, action: Dictionary, selected: bool) -> void:
	var unlocked: bool = state.unlocked
	var ready_to_unlock: bool = action.allowed and not unlocked
	if unlocked != _unlocked or ready_to_unlock != _ready_to_unlock or selected != _selected:
		_unlocked = unlocked
		_ready_to_unlock = ready_to_unlock
		_selected = selected
		queue_redraw()
	_lock.visible = not unlocked and not ready_to_unlock
	_portrait.modulate = Color.WHITE if unlocked or ready_to_unlock else Color("#817388")
	var status := "status.unlocked" if unlocked else (
		"status.unlock_ready" if ready_to_unlock else "status.locked"
	)
	var label := "%s · %s" % [UiParts.rune_name(entry), tr(status)]
	if selected:
		label += " · " + tr("orbit.selected")
	accessibility_name = label
	tooltip_text = label


func _draw() -> void:
	var point := size * 0.5
	var tint: Color = entry.color if _unlocked else (GOLD if _ready_to_unlock else LOCKED)
	draw_circle(point, 22.0, Color("#0c0a13"), true, -1, true)
	draw_arc(point, 22.0, 0.0, TAU, 40, tint, 1.5, true)
	if _selected:
		draw_arc(point, 24.0, 0.0, TAU, 40, SELECTED, 2.0, true)
		_draw_badge(point + Vector2(18, -17), SELECTED, false)
	if has_focus():
		draw_arc(point, 19.5, 0.0, TAU, 40, Color("#c0a2ef"), 1.4, true)
	if _ready_to_unlock:
		_draw_badge(point + Vector2(18, 17), GOLD, true)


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
