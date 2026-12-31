class_name RuneOrbit
extends Control

signal selected(index: int)
signal rebirth_requested
signal talent_requested
signal settings_requested

const NEBULA := preload("res://assets/ui/backgrounds/rune_nebula_cover.tres")
const MINIMUM_HEIGHT := 296.0
const CORNER_TARGET := 44.0
const CORNER_INSET := 2.0
const MIN_CORNER_TARGET := 44.0
const CORE_HIT_SIZE := Vector2(64, 64)
const MAX_RADIUS := 142.0
const COMPACT_PADDING := 23.5
const LARGE_PADDING := 31.0

var talent_gate: int
var entries: Array[Dictionary] = []
var _buttons: Array[RuneTarget] = []
var _colors: Array[Color] = []
var _energy: RuneOrbitEnergy
var _core: Button
var _settings: Button
var _talent: Button
var _talent_seal: SealOverlay
var _talent_icon: TextureRect


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	UiParts.feather_nebula(self, Vector2(24, 28))
	custom_minimum_size.y = MINIMUM_HEIGHT
	size_flags_vertical = SIZE_FILL
	_energy = RuneOrbitEnergy.new()
	add_child(_energy)
	_energy.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_energy.offset_bottom = -CORNER_TARGET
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
	_build_talent_entry()
	_settings = corner_action("SettingsEntry", preload("res://assets/ui/concept/settings.png"), settings_requested.emit)
	_settings.accessibility_name = tr("nav.settings")
	resized.connect(_position_runes)
	_position_runes()


func _build_talent_entry() -> void:
	_talent = UiParts.button("")
	_talent.name = "TalentEntry"
	_talent.custom_minimum_size = Vector2.ONE * MIN_CORNER_TARGET
	var empty := StyleBoxEmpty.new()
	for style: StringName in [&"normal", &"hover", &"pressed", &"disabled"]:
		_talent.add_theme_stylebox_override(style, empty)
	_talent.pressed.connect(talent_requested.emit)
	add_child(_talent)
	_talent.set_anchors_and_offsets_preset(PRESET_BOTTOM_LEFT)
	_talent_icon = UiParts.icon(TalentTree.ENTRY_ICON, 0)
	_talent.add_child(_talent_icon)
	_talent_icon.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_talent_seal = SealOverlay.new()
	_talent.add_child(_talent_seal)
	_talent_seal.set_anchors_and_offsets_preset(PRESET_FULL_RECT)


func corner_action(node_name: String, texture: Texture2D, callback: Callable) -> Button:
	var button := UiParts.button("")
	button.name = node_name
	button.theme_type_variation = &"OrbitEffectChip"
	button.custom_minimum_size = Vector2.ONE * CORNER_TARGET
	add_child(button)
	button.pressed.connect(callback)
	var icon := UiParts.icon(texture, 0)
	button.add_child(icon)
	icon.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	icon.offset_left = 4
	icon.offset_right = -4
	icon.offset_top = 3
	icon.offset_bottom = -3
	return button


func refresh(view: Dictionary, current: int, rebirth_ready: bool, pairs: Array[Vector2i]) -> void:
	var producing := PackedByteArray()
	var mastery: Dictionary = view.get("mastery_details", {})
	for index: int in _buttons.size():
		var id: String = entries[index].id
		var state: Dictionary = view.runes[id]
		_buttons[index].refresh(state, view.rune_actions[id], index == current, view.active, view.reduced_motion)
		_buttons[index].display_mastery(mastery.get(id, {}))
		producing.append(int(state.unlocked))
	_core.accessibility_name = tr("layer.rebirth")
	_core.tooltip_text = _core.accessibility_name
	_core.visible = true
	_core.disabled = not view.active
	var sealed: bool = view.get("awakening", {}).get("ts", 0) < talent_gate
	_talent.disabled = sealed or not view.active
	_talent.accessibility_name = tr("nav.talent")
	_settings.accessibility_name = tr("nav.settings")
	_settings.tooltip_text = _settings.accessibility_name
	_talent.accessibility_description = tr("awakening.unlock_cycle") % talent_gate if sealed else ""
	_talent.tooltip_text = _talent.accessibility_description if sealed else _talent.accessibility_name
	_talent_icon.modulate = Color("#a899b8") if sealed else Color.WHITE
	_talent_seal.display(SealOverlay.State.SEALED if sealed else SealOverlay.State.OPEN, view.reduced_motion)
	_energy.refresh(_colors, producing, view.active and not view.reduced_motion, rebirth_ready, pairs)


func circle_height() -> float:
	return size.y - CORNER_TARGET if size.y >= 280.0 else size.y


func _radius() -> float:
	var half_extent := minf(size.x, circle_height()) * 0.5
	var padding := lerpf(COMPACT_PADDING, LARGE_PADDING, clampf((half_extent - 112.0) / 38.0, 0.0, 1.0))
	return clampf(half_extent - padding - 6.0, 0.0, MAX_RADIUS)


func _position_runes() -> void:
	var radius := _radius()
	var center := Vector2(size.x, circle_height()) * 0.5
	_energy.offset_bottom = circle_height() - size.y
	var portrait_radius := roundf(lerpf(18.0, 28.0, clampf((radius - 79.0) / 54.0, 0.0, 1.0)))
	for index: int in _buttons.size():
		var point := center + RuneOrbitEnergy.radial_direction(index, _buttons.size()) * radius
		var target := _buttons[index]
		target.set_medallion_size(portrait_radius)
		target.position = point - target.size * 0.5
		target.fit_badge_in_orbit(size.y)
	_position_talent_entry()
	_settings.size = Vector2.ONE * CORNER_TARGET
	_settings.position = Vector2(size.x - CORNER_TARGET - CORNER_INSET, size.y - CORNER_TARGET - CORNER_INSET)
	_core.position = center - CORE_HIT_SIZE * 0.5
	_energy.set_orbit(radius, portrait_radius)
	queue_redraw()


func _position_talent_entry() -> void:
	var side := CORNER_TARGET
	_talent.offset_top = -side - CORNER_INSET
	_talent.offset_bottom = -CORNER_INSET
	_talent.offset_left = CORNER_INSET
	_talent.offset_right = CORNER_INSET + side


func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var backdrop_size := size
	var backdrop := Rect2(Vector2.ZERO, backdrop_size)
	var crop_size := backdrop_size * (NEBULA.get_width() / maxf(backdrop_size.x, backdrop_size.y))
	var crop := Rect2((NEBULA.get_size() - crop_size) * 0.5, crop_size)
	draw_texture_rect_region(NEBULA, backdrop, crop, Color(1.03, 0.81, 1.05))
