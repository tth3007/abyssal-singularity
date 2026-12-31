class_name FormationScreen
extends VBoxContainer

signal action_requested(quote: AwakeningQuote)
signal selector_requested

const FORMATION_ICON := preload("res://assets/ui/icons/formation_scroll.png")

var _game: GameManagerNode
var _config: Dictionary
var _runes: Dictionary
var _slots: Array[AwakeningRuneSlot] = []
var _links: Array[Control] = []
var _link_states := PackedByteArray()
var _build: Dictionary
var _first := -1
var _selector: Button
var _form_name: Label
var _effects_title: Label
var _effects_frame: PanelContainer
var _target: Label
var _bonus: Label
var _status: Label
var _note: Label


func configure(game: GameManagerNode, config: Dictionary, runes: Array[Dictionary]) -> void:
	_game = game
	_config = config
	for rune: Dictionary in runes:
		_runes[rune.id] = rune


func _ready() -> void:
	add_theme_constant_override(&"separation", 5)
	_build_selector()
	var frame := UiParts.page_frame(self)
	_target = _centered(UiParts.compact_inset(frame))
	for start: int in [0, 5]:
		var row := UiParts.row(self, 0)
		for column: int in 5:
			if column > 0:
				var link := Control.new()
				link.custom_minimum_size.x = 5
				link.mouse_filter = MOUSE_FILTER_IGNORE
				row.add_child(link)
				var link_index := _links.size()
				_links.append(link)
				_link_states.append(0)
				link.draw.connect(_draw_link.bind(link, link_index))
			var slot := AwakeningRuneSlot.new()
			slot.pressed.connect(_tap.bind(start + column))
			row.add_child(slot)
			_slots.append(slot)
	add_child(UiParts.diamond_rule())
	_status = _centered(self)
	_note = _centered(self)
	_effects_frame = UiParts.page_frame(self)
	var effects := UiParts.stack(UiParts.compact_inset(_effects_frame), 1)
	_effects_title = _centered(effects, 14)
	_bonus = _centered(effects, 14)


func _build_selector() -> void:
	var frame := UiParts.page_frame(self)
	var center := CenterContainer.new()
	center.mouse_filter = MOUSE_FILTER_IGNORE
	UiParts.compact_inset(frame).add_child(center)
	var row := UiParts.row(center, 6)
	row.mouse_filter = MOUSE_FILTER_IGNORE
	var icon := UiParts.icon(FORMATION_ICON, 28)
	icon.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(icon)
	_form_name = UiParts.label("", 14)
	_form_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(_form_name)
	_selector = UiParts.button("")
	_selector.name = "ChooseFormation"
	_selector.theme_type_variation = &"RuneBuyMode"
	_selector.remove_theme_font_size_override(&"font_size")
	_selector.custom_minimum_size = Vector2(56, 44)
	_selector.pressed.connect(selector_requested.emit)
	row.add_child(_selector)
	# Same 26px purple face within a 44px touch target as approved buy-mode controls.
	var active_face := _selector.get_theme_stylebox(&"pressed", &"RuneBuyMode")
	for style: StringName in [&"normal", &"hover", &"pressed"]:
		_selector.add_theme_stylebox_override(style, active_face)
	_selector.add_theme_stylebox_override(&"disabled", _selector.get_theme_stylebox(&"normal", &"RuneBuyMode"))


func _centered(parent: Container, font_size := 14) -> Label:
	var label := UiParts.wrapped("", font_size)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(label)
	return label


func refresh(view: Dictionary) -> void:
	_build = view.get("awakening", {})
	if _build.is_empty():
		return
	var id: String = _build.selected
	var form: Dictionary = _config.forms[id]
	var enabled: bool = view.active and _game.preview_awakening(AwakeningQuote.Action.SELECT, id).ok
	_selector.disabled = not view.active
	_selector.text = tr("awakening.change_formation")
	_selector.accessibility_name = tr("awakening.choose_form")
	_form_name.text = AwakeningDisplay.form_name(id)
	_form_name.accessibility_name = _form_name.text
	_effects_title.text = tr("awakening.effects")
	_bonus.text = AwakeningDisplay.form_bonus(form)
	var state := tr("awakening.formation_active" if view.formation_active else "awakening.formation_inactive")
	if not view.formation_active:
		_bonus.text += " (%s)" % state
	_bonus.modulate = AwakeningDisplay.MINT if view.formation_active else _bonus.get_theme_color(&"font_color", &"MutedLabel")
	_effects_frame.accessibility_name = " · ".join([_effects_title.text, _bonus.text])
	if view.formation_active:
		_effects_frame.accessibility_name += " · " + state
	_effects_frame.tooltip_text = _effects_frame.accessibility_name
	_target.text = _template_text(form.slots)
	var count := _refresh_slots(view, form.slots, enabled)
	_status.text = tr("awakening.formation_progress") % [count, _slots.size()]
	_note.visible = not view.formation_active
	if not enabled:
		_note.text = AwakeningDisplay.gate(form.ts)
	else:
		_note.text = tr("awakening.swap_hint" if count != _slots.size() else "awakening.open_all")


func _template_text(template: Array) -> String:
	var names := PackedStringArray()
	for id: String in template:
		names.append(tr("rune.%s.short" % id))
	return " · ".join(names.slice(0, 5)) + "\n" + " · ".join(names.slice(5, 10))


func _refresh_slots(view: Dictionary, template: Array, enabled: bool) -> int:
	var matched := 0
	var valid := PackedByteArray()
	for index: int in _slots.size():
		var id: String = _build.slots[index]
		var correct: bool = id == template[index]
		matched += int(correct)
		var opened: bool = view.runes[id].unlocked
		valid.append(int(opened and correct))
		_slots[index].display(_runes[id], tr("rune.%s.short" % id), opened, _first == index,
			int(correct) if opened else -1, enabled, view.reduced_motion)
	for index: int in _links.size():
		var left := floori(index / 4.0) * 5 + index % 4
		var active: int = int(valid[left] and valid[left + 1])
		if _link_states[index] != active:
			_link_states[index] = active
			_links[index].queue_redraw()
	return matched


func _draw_link(link: Control, index: int) -> void:
	if _link_states[index] == 0:
		return
	var y := AwakeningRuneSlot.PORTRAIT_SIZE * 0.5
	link.draw_line(Vector2(0, y), Vector2(link.size.x, y), AwakeningDisplay.MINT, 2.0, true)



func clear_slot_selection() -> void:
	_first = -1


func _tap(index: int) -> void:
	var first := _first
	_first = -1 if first == index or first >= 0 else index
	if first >= 0 and first != index:
		action_requested.emit(_game.preview_awakening(
			AwakeningQuote.Action.SWAP, _build.slots[first], _build.slots[index]))
	refresh(_game.ui_snapshot("x1", "awakening"))
