class_name FormationSelector
extends VBoxContainer

signal selected(quote: AwakeningQuote)

var _game: GameManagerNode
var _forms: Dictionary
var _rows: Dictionary[String, Dictionary] = {}


func configure(game: GameManagerNode, forms: Dictionary) -> void:
	_game = game
	_forms = forms
	add_theme_constant_override(&"separation", 4)
	for id: String in _forms:
		_add_row(id)


func _add_row(id: String) -> void:
	var button := UiParts.button("")
	button.name = "Choose_" + id
	button.custom_minimum_size.y = AwakeningDisplay.ROW_HEIGHT
	button.theme_type_variation = &"CompactAction"
	add_child(button)
	var row := UiParts.row(button, 5)
	row.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 6)
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_child(UiParts.icon(AwakeningDisplay.FORM_ICONS[id], 35))
	var copy := UiParts.stack(row, 0)
	copy.mouse_filter = MOUSE_FILTER_IGNORE
	copy.size_flags_horizontal = SIZE_EXPAND_FILL
	copy.size_flags_vertical = SIZE_SHRINK_CENTER
	var title := UiParts.label("", 14)
	title.clip_text = true
	copy.add_child(title)
	var bonus := UiParts.label("", 12)
	bonus.modulate = AwakeningDisplay.MINT
	copy.add_child(bonus)
	var state := UiParts.label("", 12)
	row.add_child(state)
	var info := {"button": button, "title": title, "bonus": bonus, "state": state, "quote": null}
	button.pressed.connect(func() -> void: selected.emit(info.quote))
	_rows[id] = info


func refresh(build: Dictionary) -> void:
	for id: String in _rows:
		var row := _rows[id]
		var form: Dictionary = _forms[id]
		var quote := _game.preview_awakening(AwakeningQuote.Action.SELECT, id)
		row.quote = quote
		var current: bool = build.selected == id and quote.ok
		var owned: bool = form.price == 0 or id in build.purchased_forms
		var status := _status(form, build.ts, owned, current)
		var button := row.button as Button
		button.disabled = not quote.ok or current
		button.theme_type_variation = &"ShopPrice" if current else &"CompactAction"
		if current:
			button.add_theme_stylebox_override(&"disabled", AwakeningDisplay.framed(
				AwakeningDisplay.GOLD, button.get_theme_stylebox(&"normal")))
		else:
			button.remove_theme_stylebox_override(&"disabled")
		row.title.text = AwakeningDisplay.form_name(id)
		row.bonus.text = AwakeningDisplay.form_bonus(form)
		row.state.text = status
		button.accessibility_name = " · ".join([row.title.text, row.bonus.text, status])


func _status(form: Dictionary, ts: int, owned: bool, current: bool) -> String:
	if current:
		return tr("awakening.current")
	if ts < form.ts:
		return AwakeningDisplay.gate(form.ts)
	if owned:
		return tr("awakening.owned")
	return tr("awakening.price_short") % form.price
