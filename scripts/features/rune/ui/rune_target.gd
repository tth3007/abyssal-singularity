class_name RuneTarget
extends Button

const ASCENSION_READY_ICON := preload("res://assets/ui/icons/rune_ascension_ready.png")
const HIT_SIZE := Vector2(48, 48)

const GOLD := Color("#f0ce78")
const SELECTED := Color("#f2cc74")
const LOCKED := Color("#665a72")

var entry: Dictionary
var _visual_radius := 18.0
var _portrait: RunePortrait
var _seal: SealOverlay
var _lotus: TextureRect
var _laurel: TextureRect
var _highlight: Control
var _art_scale: float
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
	_laurel = UiParts.icon(null, 0)
	add_child(_laurel)
	_laurel.set_anchors_and_offsets_preset(PRESET_CENTER)
	_seal = SealOverlay.new()
	_seal.medallion = true
	add_child(_seal)
	_seal.set_anchors_and_offsets_preset(PRESET_CENTER)
	_art_scale = get_theme_constant(&"orbit_art_percent", &"ShellTokens") / 100.0
	var lotus_side := float(get_theme_constant(&"orbit_lotus_size", &"ShellTokens"))
	_lotus = UiParts.icon(ASCENSION_READY_ICON, lotus_side)
	add_child(_lotus)
	_lotus.set_anchors_and_offsets_preset(PRESET_CENTER)
	_lotus.hide()
	_highlight = Control.new()
	_highlight.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_highlight)
	_highlight.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_highlight.draw.connect(_draw_highlight)
	set_medallion_size(_visual_radius)
	resized.connect(queue_redraw)
	focus_entered.connect(_highlight.queue_redraw)
	focus_exited.connect(_highlight.queue_redraw)


func set_medallion_size(radius: float) -> void:
	_visual_radius = radius
	var hit_side := maxf(HIT_SIZE.x, 2.0 * (radius + 3.0))
	size = Vector2.ONE * hit_side
	_set_insets(_portrait, (radius - 2.0) * _art_scale)
	# A small separate badge below the medallion, never a wreath over the artwork.
	var laurel_radius := radius * 0.34 * _art_scale
	_set_insets(_laurel, laurel_radius)
	var drop := radius * _art_scale + laurel_radius * 0.65
	_laurel.offset_top += drop
	_laurel.offset_bottom += drop
	_set_insets(_seal, (hit_side * 0.5 - 0.5) * _art_scale)
	var lotus_center := Vector2(1, -1) * radius * _art_scale * 0.72
	var half_badge := _lotus.custom_minimum_size.x * 0.5
	_lotus.offset_left = lotus_center.x - half_badge
	_lotus.offset_right = lotus_center.x + half_badge
	_lotus.offset_top = lotus_center.y - half_badge
	_lotus.offset_bottom = lotus_center.y + half_badge
	_highlight.queue_redraw()
	queue_redraw()


func fit_badge_in_orbit(bottom: float) -> void:
	# Bottommost medallion has less space. Keep its badge within the orbit
	# instead of covering the detail card; the other badges stay below the icon.
	var lower := position.y + size.y * 0.5 + _laurel.offset_bottom
	var excess := maxf(0.0, lower - bottom + 1.0)
	_laurel.offset_top -= excess
	_laurel.offset_bottom -= excess


func _set_insets(control: Control, radius: float) -> void:
	control.offset_left = -radius
	control.offset_top = -radius
	control.offset_right = radius
	control.offset_bottom = radius


func refresh(state: Dictionary, action: Dictionary, selected: bool, active: bool, reduced_motion: bool) -> void:
	var unlocked: bool = state.unlocked
	var ready_to_unlock: bool = active and action.allowed and not unlocked
	_lotus.visible = action.ascend_allowed
	if unlocked != _unlocked or ready_to_unlock != _ready_to_unlock or selected != _selected:
		_unlocked = unlocked
		_ready_to_unlock = ready_to_unlock
		_selected = selected
		_highlight.queue_redraw()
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
	if _lotus.visible:
		label += " · " + tr("status.ascend_ready")
	if selected:
		label += " · " + tr("orbit.selected")
	accessibility_name = label
	tooltip_text = label


func display_mastery(view: Dictionary) -> void:
	_laurel.texture = MasteryBadges.TEXTURES.get(view.get("tier", ""))
	_laurel.visible = _laurel.texture != null
	if _laurel.visible:
		accessibility_name += " · " + tr("mastery.action") % [tr("stat.mastery"), roundi(view.bonus * 100)]
		tooltip_text = accessibility_name


func _has_point(point: Vector2) -> bool:
	return point.distance_squared_to(size * 0.5) <= size.x * size.x * 0.25


func _draw() -> void:
	draw_set_transform(size * 0.5, 0.0, Vector2.ONE * _art_scale)
	var point := Vector2.ZERO
	# Native rune artwork already includes the ornate rim. Keep a slim state ring,
	# separate from the golden selection layer.
	var tint: Color = entry.color if _unlocked else (GOLD if _ready_to_unlock else LOCKED)
	draw_circle(point, _visual_radius - 1.5, Color("#10091a"), true, -1, true)
	if not _selected:
		draw_arc(point, _visual_radius - 0.5, 0.0, TAU, 56, Color(tint, 0.78), 0.85, true)


func _draw_highlight() -> void:
	_highlight.draw_set_transform(size * 0.5, 0.0, Vector2.ONE * _art_scale)
	var point := Vector2.ZERO
	if _selected:
		var ring := _visual_radius + 1.5
		_highlight.draw_arc(point, ring, 0.0, TAU, 56, SELECTED, 1.35, true)
		for direction: Vector2 in [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]:
			var tip := point + direction * ring
			var side := direction.orthogonal() * 2.2
			_highlight.draw_colored_polygon(PackedVector2Array([
				tip + direction * 4.5, tip + side, tip - direction * 3.2, tip - side,
			]), SELECTED)
	if has_focus():
		_highlight.draw_arc(point, _visual_radius - 3.5, 0.0, TAU, 40, Color("#c0a2ef"), 1.4, true)
