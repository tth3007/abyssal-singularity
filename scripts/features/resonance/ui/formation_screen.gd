class_name FormationScreen
extends VBoxContainer

signal action_requested(quote: AwakeningQuote)
signal selector_requested

const FORMATION_ICON := preload("res://assets/ui/icons/formation_scroll.png")

var _game: GameManagerNode
var _config: Dictionary
var _runes: Dictionary
var _slots: Array[AwakeningRuneSlot] = []
var _build: Dictionary
var _first := -1
var _selector: Button
var _form_name: Label
var _effects_title: Label
var _effects_state: Label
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
	_target = _centered(frame)
	for start: int in [0, 5]:
		var row := UiParts.row(self, 3)
		for column: int in 5:
			var slot := AwakeningRuneSlot.new()
			slot.pressed.connect(_tap.bind(start + column))
			row.add_child(slot)
			_slots.append(slot)
	add_child(UiParts.diamond_rule())
	_status = _centered(self)
	_note = _centered(self)
	var effects := UiParts.stack(UiParts.page_frame(self), 1)
	_effects_title = _centered(effects, 14)
	_bonus = _centered(effects, 14)
	_bonus.modulate = AwakeningDisplay.MINT
	_effects_state = _centered(effects, 11)


func _build_selector() -> void:
	var row := UiParts.row(UiParts.page_frame(self), 6)
	var icon := UiParts.icon(FORMATION_ICON, 28)
	icon.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(icon)
	_form_name = UiParts.label("", 14)
	_form_name.clip_text = true
	_form_name.size_flags_horizontal = SIZE_EXPAND_FILL
	_form_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_form_name.resized.connect(func() -> void: UiParts.fit_text(_form_name, _form_name.text, 14))
	row.add_child(_form_name)
	_selector = UiParts.button("")
	_selector.name = "ChooseFormation"
	_selector.theme_type_variation = &"CompactAction"
	_selector.custom_minimum_size = Vector2(68, 48)
	_selector.pressed.connect(selector_requested.emit)
	row.add_child(_selector)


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
	UiParts.fit_text(_form_name, AwakeningDisplay.form_name(id), 14)
	_effects_title.text = tr("awakening.effects")
	_bonus.text = AwakeningDisplay.form_bonus(form)
	_effects_state.text = tr("awakening.formation_active" if view.formation_active else "awakening.formation_inactive")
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
	for index: int in _slots.size():
		var id: String = _build.slots[index]
		var correct: bool = id == template[index]
		matched += int(correct)
		_slots[index].display(_runes[id], tr("rune.%s.short" % id), view.runes[id].unlocked, _first == index,
			int(correct), enabled, view.reduced_motion)
	return matched


func clear_slot_selection() -> void:
	_first = -1


func _tap(index: int) -> void:
	var first := _first
	_first = -1 if first == index or first >= 0 else index
	if first >= 0 and first != index:
		action_requested.emit(_game.preview_awakening(
			AwakeningQuote.Action.SWAP, _build.slots[first], _build.slots[index]))
	refresh(_game.ui_snapshot("x1", "awakening"))
