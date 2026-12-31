class_name ResonancePairRow
extends PanelContainer

signal pressed

const LEAF := Color("#91d6bc")
const QUIET := Color("#7c6b8e")
const PORTRAIT_SIZE := 38

var pair: Dictionary
var first: Dictionary
var second: Dictionary
var action: Button
var _names: Label
var _effect: Label
var _status: Label
var _line: Control
var _first_icon: TextureRect
var _second_icon: TextureRect
var _seals: Array[SealOverlay] = []
var _pulse: Tween
var _frame: StyleBoxTexture
var _active_frame: StyleBoxTexture
var _was_active := false
var _linked := false


func _ready() -> void:
	theme_type_variation = &"ProgressionPair"
	custom_minimum_size.y = AwakeningDisplay.ROW_HEIGHT
	_frame = get_theme_stylebox(&"panel").duplicate() as StyleBoxTexture
	_frame.content_margin_top = 6
	_frame.content_margin_bottom = 6
	_frame.content_margin_left = 8
	_frame.content_margin_right = 8
	add_theme_stylebox_override(&"panel", _frame)
	_active_frame = _frame.duplicate() as StyleBoxTexture
	_active_frame.modulate_color = Color(1.08, 1.14, 1.12)
	var row := UiParts.row(self, 7)
	_build_pair(row)
	action = UiParts.button("")
	action.theme_type_variation = &"ProgressionAction"
	action.custom_minimum_size = Vector2(44, 44)
	action.size_flags_vertical = SIZE_SHRINK_CENTER
	action.draw.connect(_draw_action)
	action.pressed.connect(func() -> void: pressed.emit())
	row.add_child(action)


func _build_pair(top: HBoxContainer) -> void:
	var portraits := UiParts.row(top, 1)
	portraits.size_flags_vertical = SIZE_SHRINK_CENTER
	portraits.draw.connect(func() -> void:
		var x := portraits.size.x + 3.5
		portraits.draw_line(Vector2(x, 1), Vector2(x, portraits.size.y - 1), Color("#674b7d"))
	)
	_first_icon = UiParts.icon(first.icon, PORTRAIT_SIZE)
	portraits.add_child(_first_icon)
	_line = Control.new()
	_line.custom_minimum_size = Vector2(22, 22)
	_line.mouse_filter = MOUSE_FILTER_IGNORE
	_line.draw.connect(_draw_link)
	portraits.add_child(_line)
	_second_icon = UiParts.icon(second.icon, PORTRAIT_SIZE)
	portraits.add_child(_second_icon)
	for icon: TextureRect in [_first_icon, _second_icon]:
		var seal := SealOverlay.new()
		icon.add_child(seal)
		seal.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		_seals.append(seal)
	var details := UiParts.stack(top, 0)
	details.size_flags_horizontal = SIZE_EXPAND_FILL
	details.size_flags_vertical = SIZE_SHRINK_CENTER
	_names = UiParts.label("", 14)
	_names.clip_text = true
	_names.resized.connect(func() -> void: UiParts.fit_text(_names, _names.text, 14))
	details.add_child(_names)
	_effect = UiParts.label("", 12)
	_effect.clip_text = true
	_effect.resized.connect(func() -> void: UiParts.fit_text(_effect, _effect.text, 12))
	details.add_child(_effect)
	_status = UiParts.label("", 10, true)
	_status.clip_text = true
	_status.resized.connect(func() -> void: UiParts.fit_text(_status, _status.text, 10))
	details.add_child(_status)


func refresh(view: Dictionary, enabled: bool, reduced_motion: bool, runes: Dictionary) -> void:
	_names.text = "%s · %s" % [tr("rune.%s.short" % first.id), tr("rune.%s.short" % second.id)]
	_effect.text = tr("resonance.effect." + pair.effect) % UiParts.localized_decimal(String.num(pair.value, 4))
	_linked = view.linked
	var active: bool = view.linked and view.ready
	var accent: Color = second.color.lightened(0.26)
	_effect.add_theme_color_override(&"font_color", LEAF if active else accent)
	UiParts.fit_text(_names, _names.text, 14)
	UiParts.fit_text(_effect, _effect.text, 12)
	_status.text = tr(_status_key(view))
	if not view.replace.is_empty():
		_status.text = tr("awakening.replace_preference")
	elif not view.allowed and pair.has("ts"):
		_status.text = AwakeningDisplay.gate(pair.ts) if view.owned else tr("awakening.pair_gate") % [pair.ts, pair.price]
	UiParts.fit_text(_status, _status.text, 10)
	for index: int in _seals.size():
		var unlocked: bool = runes[pair.rune_ids[index]].unlocked
		var icon := _seals[index].get_parent() as TextureRect
		icon.self_modulate.a = 1.0 if unlocked else 0.79
		_seals[index].display(SealOverlay.State.OPEN if unlocked else SealOverlay.State.SEALED, reduced_motion)
	var verb := tr("action.disconnect" if view.linked else "action.connect")
	action.disabled = not enabled or not view.available or not view.ready
	action.accessibility_name = "%s · %s" % [verb, _names.text]
	action.accessibility_description = "%s · %s" % [_effect.text, _status.text]
	action.tooltip_text = action.accessibility_description
	action.queue_redraw()
	_refresh_link(active, reduced_motion)


func _status_key(view: Dictionary) -> String:
	if view.linked:
		return "resonance.active" if view.ready else "resonance.dormant"
	if view.ready and not view.available:
		return "resonance.no_slot"
	return "resonance.available" if view.ready else "resonance.waiting"


func _refresh_link(active: bool, reduced_motion: bool) -> void:
	if active != _was_active:
		if active:
			add_theme_stylebox_override(&"panel", _active_frame)
		else:
			add_theme_stylebox_override(&"panel", _frame)
	_line.pivot_offset = _line.size * 0.5
	if (reduced_motion or not active) and _pulse != null:
		_pulse.kill()
		_pulse = null
		_line.scale = Vector2.ONE
	elif active and not _was_active and not reduced_motion:
		_pulse = create_tween()
		_pulse.tween_property(_line, "scale", Vector2(1.25, 1.25), 0.12)
		_pulse.tween_property(_line, "scale", Vector2.ONE, 0.2)
	_was_active = active
	_line.queue_redraw()


func _draw_link() -> void:
	var center := _line.size * 0.5
	var start := Vector2(0, center.y)
	var end := Vector2(_line.size.x, center.y)
	if _was_active:
		for strand: int in 2:
			var points := PackedVector2Array()
			for index: int in 13:
				var fraction := index / 12.0
				points.append(Vector2(_line.size.x * fraction,
					center.y + sin(fraction * TAU + strand * PI) * 4.5))
			_line.draw_polyline(points, first.color.lightened(0.4) if strand == 0 else second.color.lightened(0.4), 1.8, true)
	elif _linked:
		_line.draw_line(start, end, QUIET.lightened(0.3), 2.0, true)
	else:
		_line.draw_dashed_line(start, end, QUIET, 1.0, 3.0, true, true)


func _draw_action() -> void:
	var center := action.size * 0.5
	var tint := Color("#736583") if action.disabled else Color("#dabeff")
	if _was_active and not action.disabled:
		tint = Color("#ffd0e8")
	for side: float in [-1.0, 1.0]:
		var link := center + Vector2(side * (6.0 if _linked else 4.0), side * -2.0)
		action.draw_set_transform(link, -0.48)
		var arc := 0.60 if _linked else 0.0
		var facing := PI if side > 0 else 0.0
		action.draw_arc(Vector2.ZERO, 4.7, facing + arc, facing + TAU - arc, 20, tint, 1.6, true)
	action.draw_set_transform(Vector2.ZERO)
	if _linked:
		action.draw_line(center + Vector2(-2, -5), center + Vector2(-4, -8), tint, 1.0, true)
		action.draw_line(center + Vector2(2, 5), center + Vector2(4, 8), tint, 1.0, true)
