class_name ResonancePairRow
extends PanelContainer

signal pressed

const LEAF := Color("#91d6bc")
const QUIET := Color("#7c6b8e")
const PORTRAIT_SIZE := 38
const DETAIL_HEIGHT := 44

var pair: Dictionary
var first: Dictionary
var second: Dictionary
var action: Button
var _names: Label
var _effect: Label
var _status: Label
var _details: Control
var _fit_signature: Array = []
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
	# Fixed 56px row = 6px top + 44px content + 6px bottom.
	# Font fallback metrics differ between headless and rendered devices; prevent
	# the three text lines from increasing the HBox/Panel minimum height.
	_details = Control.new()
	_details.mouse_filter = MOUSE_FILTER_IGNORE
	_details.custom_minimum_size.y = DETAIL_HEIGHT
	_details.size_flags_horizontal = SIZE_EXPAND_FILL
	_details.size_flags_vertical = SIZE_SHRINK_CENTER
	top.add_child(_details)
	_names = UiParts.label("", 14)
	_effect = UiParts.label("", 12)
	_status = UiParts.label("", 10, true)
	for label: Label in [_names, _effect, _status]:
		label.clip_text = true
		label.mouse_filter = MOUSE_FILTER_IGNORE
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_details.add_child(label)
	_details.resized.connect(_fit_details)


func _fit_details() -> void:
	if _details.size.x <= 0.0:
		return
	var signature := [_details.size.x, _names.text, _effect.text, _status.text]
	if signature == _fit_signature:
		return
	_fit_signature = signature
	var labels: Array[Label] = [_names, _effect, _status]
	var preferred := [14, 12, 10]
	for index: int in labels.size():
		var label := labels[index]
		label.size.x = _details.size.x
		UiParts.fit_text(label, label.text, preferred[index])
	# Fit real measured heights, including fallback glyphs, without cropping the
	# text or sacrificing the 44px actionable control. Only reduce when needed.
	var heights := PackedFloat32Array()
	heights.resize(labels.size())
	while true:
		var total := 0.0
		var candidate := -1
		var largest := 0
		for index: int in labels.size():
			var label := labels[index]
			heights[index] = ceilf(label.get_combined_minimum_size().y)
			total += heights[index]
			var font_size := label.get_theme_font_size(&"font_size")
			if font_size > 10 and font_size > largest:
				candidate = index
				largest = font_size
		if total <= DETAIL_HEIGHT or candidate == -1:
			var y := maxf(0.0, floorf((DETAIL_HEIGHT - total) / 2.0))
			for index: int in labels.size():
				labels[index].position = Vector2(0, y)
				labels[index].size = Vector2(_details.size.x, heights[index])
				y += heights[index]
			break
		labels[candidate].add_theme_font_size_override(&"font_size", largest - 1)


func refresh(view: Dictionary, enabled: bool, reduced_motion: bool, runes: Dictionary) -> void:
	_names.text = "%s · %s" % [tr("rune.%s.short" % first.id), tr("rune.%s.short" % second.id)]
	var full_effect := tr("resonance.effect." + pair.effect) % UiParts.coefficient_number(pair.value, pair.effect == "exponent_bonus" or pair.effect == "upgrade_cost_multiplier")
	_effect.text = tr("resonance.short." + pair.effect) % UiParts.coefficient_number(pair.value, pair.effect == "exponent_bonus" or pair.effect == "upgrade_cost_multiplier")
	_linked = view.linked
	var active: bool = view.linked and view.ready
	var accent: Color = second.color.lightened(0.26)
	_effect.add_theme_color_override(&"font_color", LEAF if active else accent)
	_status.text = tr(_status_key(view))
	if not view.replace.is_empty():
		_status.text = tr("awakening.replace_preference")
	elif not view.allowed and pair.has("ts"):
		_status.text = AwakeningDisplay.gate(pair.ts) if view.owned else tr("awakening.pair_gate_short") % [pair.ts, pair.price]
	_fit_details()
	for index: int in _seals.size():
		var unlocked: bool = runes[pair.rune_ids[index]].unlocked
		var icon := _seals[index].get_parent() as TextureRect
		icon.self_modulate.a = 1.0 if unlocked else 0.79
		_seals[index].display(SealOverlay.State.OPEN if unlocked else SealOverlay.State.SEALED, reduced_motion)
	var verb := tr("action.disconnect" if view.linked else "action.connect")
	action.disabled = not enabled or not view.available or not view.ready
	action.accessibility_name = "%s · %s" % [verb, _names.text]
	var full_status := tr("awakening.pair_gate") % [pair.ts, pair.price] if not view.allowed and pair.has("ts") and not view.owned else _status.text
	action.accessibility_description = "%s · %s" % [full_effect, full_status]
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
