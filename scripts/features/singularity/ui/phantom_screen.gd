class_name PhantomScreen
extends VBoxContainer

signal purchase_requested(quote: PhantomQuote)

const ENERGY := preload("res://assets/ui/icons/mvp2/purification/energy.png")
const ART := {
	"rune": preload("res://assets/ui/icons/mvp2/phantom_rune_training.svg"),
	"ascension": ResetPreview.ASCEND_ICON,
	"rebirth": preload("res://assets/ui/icons/rebirth.png"),
	"soul_shop": preload("res://assets/ui/icons/nav_soul_hall.png"),
	"talent": TalentTree.ENTRY_ICON,
}
var game: GameManagerNode
var rows: Dictionary[String, Dictionary] = {}
var minimum: LineEdit
var minimum_apply: Button
var shop_priority: OptionButton
var talent_priority: OptionButton
var _energy: Label
var _rate: Label
var _active := false
var _last_threshold := ""


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_PASS
	add_theme_constant_override(&"separation", 5)
	var resource := UiParts.row(UiParts.compact_inset(UiParts.page_frame(self), Vector2(10, 8)), 8)
	resource.alignment = BoxContainer.ALIGNMENT_CENTER
	resource.add_child(UiParts.icon(ENERGY, 25))
	_energy = _label(resource, 15)
	_energy.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_rate = _label(resource, 12)
	_rate.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_rate.modulate = Color("#a5f68a")
	for id: String in ART:
		_build_card(id)
	visibility_changed.connect(func() -> void:
		if not is_visible_in_tree():
			_clear_notices()
		elif game != null and game.phantoms.available():
			refresh.call_deferred(_active)
	)


func _build_card(id: String) -> void:
	var card := UiParts.stack(UiParts.compact_inset(UiParts.page_frame(self), Vector2(10, 8)), 3)
	var row := UiParts.row(card, 6)
	row.custom_minimum_size.y = 48
	var art := UiParts.icon(ART[id], 32)
	row.add_child(art)
	var detail := UiParts.stack(row, 1)
	detail.size_flags_horizontal = SIZE_EXPAND_FILL
	detail.alignment = BoxContainer.ALIGNMENT_CENTER
	var title := _label(detail, 14)
	var status := _label(detail, 12)
	var action := UiParts.button("")
	action.theme_type_variation = &"CompactAction"
	action.custom_minimum_size = Vector2(84, 44)
	action.clip_text = true
	action.add_theme_font_size_override(&"font_size", 12)
	action.add_theme_constant_override(&"icon_max_width", 16)
	action.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(action)
	var choices := UiParts.row(row, 3)
	var group := ButtonGroup.new()
	var on := _toggle(choices, group, id, true)
	var off := _toggle(choices, group, id, false)
	choices.hide()
	var notice := UiParts.wrapped("", 12)
	notice.modulate = Color("#f0a9b2")
	card.add_child(notice)
	notice.hide()
	var extra := UiParts.stack(card, 3)
	rows[id] = {"title": title, "status": status, "action": action, "extra": extra, "quote": null,
		"owned": false, "enabled": false, "choices": choices, "on": on, "off": off, "notice": notice}
	action.pressed.connect(func() -> void:
		var quote: PhantomQuote = rows[id].quote
		if not rows[id].owned and quote != null and quote.ok:
			purchase_requested.emit(quote)
	)
	match id:
		"rebirth": _build_threshold(extra)
		"soul_shop": shop_priority = _build_priority(extra, id, game.phantoms.priority_options("soul_shop"))
		"talent": talent_priority = _build_priority(extra, id, game.phantoms.priority_options("talent"))
	extra.hide()


func _toggle(parent: HBoxContainer, group: ButtonGroup, id: String, enabled: bool) -> Button:
	var button := UiParts.button("")
	button.theme_type_variation = &"SettingsToggle"
	button.custom_minimum_size = Vector2(44, 44)
	button.add_theme_font_size_override(&"font_size", 11)
	button.toggle_mode = true
	button.button_group = group
	button.pressed.connect(func() -> void:
		if rows[id].enabled != enabled:
			_report(id, game.phantoms.set_enabled(id, enabled))
	)
	parent.add_child(button)
	return button


func _label(parent: Container, size: int) -> Label:
	var label := UiParts.label("", size)
	label.size_flags_horizontal = SIZE_EXPAND_FILL
	label.clip_text = true
	label.resized.connect(func() -> void: UiParts.fit_text(label, label.text, size))
	parent.add_child(label)
	return label


func _build_threshold(parent: VBoxContainer) -> void:
	parent.add_child(UiParts.thin_rule())
	parent.add_child(UiParts.label("phantom.minimum", 12))
	var row := UiParts.row(parent, 4)
	minimum = LineEdit.new()
	minimum.max_length = 48
	minimum.custom_minimum_size = Vector2(80, 44)
	minimum.size_flags_horizontal = SIZE_EXPAND_FILL
	minimum.alignment = HORIZONTAL_ALIGNMENT_CENTER
	minimum.theme_type_variation = &"CompactEdit"
	minimum.accessibility_name = tr("phantom.minimum")
	row.add_child(minimum)
	minimum_apply = UiParts.button("action.confirm")
	minimum_apply.theme_type_variation = &"CompactAction"
	minimum_apply.custom_minimum_size = Vector2(82, 44)
	minimum_apply.pressed.connect(func() -> void: _report("rebirth", game.phantoms.set_minimum(minimum.text)))
	row.add_child(minimum_apply)


func _build_priority(parent: VBoxContainer, kind: String, ids: Array) -> OptionButton:
	parent.add_child(UiParts.thin_rule())
	var row := UiParts.row(parent, 5)
	row.add_child(UiParts.wrapped("phantom.priority", 12))
	var option := OptionButton.new()
	option.theme_type_variation = &"SettingsOption"
	option.custom_minimum_size = Vector2(140, 44)
	option.add_theme_font_size_override(&"font_size", 12)
	for id: String in ids:
		option.add_item(tr("phantom.priority." + id))
		option.set_item_metadata(option.item_count - 1, id)
	row.add_child(option)
	option.item_selected.connect(func(index: int) -> void:
		_report(kind, game.phantoms.set_priority(kind, option.get_item_metadata(index))))
	return option


func _refresh_priority(option: OptionButton, value: String, active: bool) -> void:
	for i: int in option.item_count:
		var id: String = option.get_item_metadata(i)
		option.set_item_text(i, tr("phantom.priority." + id))
		if id == value:
			option.select(i)
	option.disabled = not active


func refresh(active: bool) -> void:
	_active = active
	var view := game.phantoms.view()
	UiParts.fit_text(_energy, tr("purification.energy") + " " + UiParts.wallet_number(view.energy), 15)
	UiParts.fit_text(_rate, tr("purification.rate_hour") % UiParts.hourly_number(view.energy_rate), 12)
	for item: Dictionary in view.rows:
		var id: String = item.id
		var row := rows[id]
		var quote := game.phantoms.preview_purchase(id)
		row.quote = quote
		row.owned = item.owned
		row.enabled = item.enabled
		UiParts.fit_text(row.title, tr("phantom." + id), 14)
		row.extra.visible = item.owned and id in ["rebirth", "soul_shop", "talent"]
		var status := tr("phantom.ready") if item.owned else tr("purification.unlock") % item.gate
		if item.unlocked and not item.owned:
			status = ""
		elif item.owned and id == "rune":
			status = tr("phantom.mode") % ("MAX" if view.mode == "max" else view.mode)
		UiParts.fit_text(row.status, status, 12)
		row.status.visible = not status.is_empty()
		row.status.modulate = Color("#a5f68a") if item.owned else Color("#aaa6c1")
		row.action.visible = not item.owned
		row.choices.visible = item.owned
		row.action.text = UiParts.wallet_number(item.cost) if item.unlocked else tr("status.sealed")
		row.on.text = tr("settings.effects_on")
		row.off.text = tr("settings.effects_off")
		row.on.disabled = not active
		row.off.disabled = not active
		row.on.set_pressed_no_signal(item.enabled)
		row.off.set_pressed_no_signal(not item.enabled)
		row.action.icon = ENERGY if item.unlocked and not item.owned else null
		row.action.disabled = not active or (not item.owned and not quote.ok)
		row.action.modulate = Color("#a5f68a") if item.enabled else Color.WHITE
		row.action.accessibility_name = tr("phantom." + id) + " · " + row.action.text
	var threshold := BigNumber.deserialize(view.minimum_reward)
	var current := _threshold_text(threshold)
	var rebirth_row := rows["rebirth"]
	if rebirth_row.owned and current == "0" and rebirth_row.notice.text.is_empty():
		rebirth_row.notice.text = tr("phantom.threshold_required")
		rebirth_row.notice.show()
	elif rebirth_row.notice.text == tr("phantom.threshold_required"):
		rebirth_row.notice.visible = rebirth_row.owned and current == "0"
		if not rebirth_row.notice.visible:
			rebirth_row.notice.text = ""
	if current != _last_threshold and not minimum.has_focus():
		minimum.text = "" if current == "0" else current
		_last_threshold = current
	minimum.editable = active
	minimum_apply.disabled = not active
	_refresh_priority(shop_priority, view.shop_priority, active)
	_refresh_priority(talent_priority, view.talent_priority, active)


func _threshold_text(number: BigNumber) -> String:
	if number.compare(BigNumber.new()) == 0:
		return "0"
	var raw := number.serialize()
	var exponent := number.decimal_exponent()
	if exponent >= 0 and exponent <= 14:
		return str(int(roundf(float(raw.m) * pow(10.0, exponent))))
	return str(raw.m) + "e" + str(raw.e)


func _clear_notices() -> void:
	for row: Dictionary in rows.values():
		row.notice.text = ""
		row.notice.hide()


func _report(id: String, result: ProgressionResult) -> void:
	_clear_notices()
	var notice: Label = rows[id].notice
	if not result.ok:
		notice.text = tr("phantom.invalid_setting" if result.error_code == ProgressionResult.Code.INVALID_TARGET else ResetPreview.error_key(result))
		notice.show()
		if id == "rebirth" and result.error_code == ProgressionResult.Code.INVALID_TARGET:
			minimum.grab_focus()
	refresh(_active)
