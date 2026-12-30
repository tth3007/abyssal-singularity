class_name AwakeningShop
extends VBoxContainer

signal purchase_requested(quote: AwakeningQuote)

var _game: GameManagerNode
var _items: Array[Dictionary] = []


func configure(game: GameManagerNode, config: Dictionary, runes: Array[Dictionary],
		action: AwakeningQuote.Action) -> void:
	_game = game
	size_flags_horizontal = SIZE_EXPAND_FILL
	add_theme_constant_override(&"separation", 0)
	if action == AwakeningQuote.Action.FORM:
		for id: String in config.forms:
			var form: Dictionary = config.forms[id]
			if form.price > 0:
				_add_item(action, id, form, [], AwakeningDisplay.FORM_ICONS[id])
		return
	var entries := {}
	for entry: Dictionary in runes:
		entries[entry.id] = entry
	for definition: Dictionary in game.ui_catalog().resonance_pairs:
		var id: String = definition.id
		var pair: Dictionary = config.pairs[id]
		if pair.price > 0:
			var first: Dictionary = entries[definition.rune_ids[0]]
			var second: Dictionary = entries[definition.rune_ids[1]]
			_add_item(action, id, pair, [first, second], first.icon)


func _add_item(action: AwakeningQuote.Action, id: String, info: Dictionary, runes: Array,
		texture: Texture2D) -> void:
	if not _items.is_empty():
		add_child(UiParts.diamond_rule())
	var card := PanelContainer.new()
	card.theme_type_variation = &"ShopRow"
	card.custom_minimum_size.y = AwakeningDisplay.ROW_HEIGHT
	add_child(card)
	var row := UiParts.row(card)
	var icon := UiParts.icon(texture, 30)
	icon.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(icon)
	var copy := UiParts.stack(row, 0)
	copy.size_flags_horizontal = SIZE_EXPAND_FILL
	copy.size_flags_vertical = SIZE_SHRINK_CENTER
	var title := UiParts.label("", 14)
	copy.add_child(title)
	title.clip_text = true
	title.resized.connect(func() -> void: UiParts.fit_text(title, title.text, 14))
	var gate := UiParts.label("", 12, true)
	gate.clip_text = true
	gate.resized.connect(func() -> void: UiParts.fit_text(gate, gate.text, 12))
	copy.add_child(gate)
	var price := UiParts.button("")
	price.name = "Buy_" + id
	price.custom_minimum_size = Vector2(72, 44)
	price.size_flags_vertical = SIZE_SHRINK_CENTER
	price.theme_type_variation = &"ShopPrice"
	row.add_child(price)
	var item := {"action": action, "id": id, "info": info, "runes": runes,
		"title": title, "gate": gate, "price": price, "quote": null}
	price.pressed.connect(func() -> void:
		if not price.disabled and price.is_visible_in_tree():
			purchase_requested.emit(item.quote))
	_items.append(item)


func refresh(active: bool, ts: int) -> void:
	for item: Dictionary in _items:
		var quote := _game.preview_awakening(item.action, item.id)
		item.quote = quote
		var title := item.title as Label
		if item.runes.is_empty():
			title.text = AwakeningDisplay.form_name(item.id)
		else:
			title.text = " · ".join([UiParts.rune_name(item.runes[0]), UiParts.rune_name(item.runes[1])])
		UiParts.fit_text(title, title.text, 14)
		var owned := quote.error_code == ProgressionResult.Code.ALREADY_OWNED
		var gate := item.gate as Label
		UiParts.fit_text(gate, tr("awakening.owned") if owned else AwakeningDisplay.gate(item.info.ts), 12)
		gate.modulate = Color.WHITE if ts >= item.info.ts else Color("#d0aadb")
		var price := item.price as Button
		AwakeningDisplay.price(price, quote, active)
		if owned:
			price.text = "✓"
			price.icon = null
			price.accessibility_name = tr("awakening.owned")
			price.tooltip_text = price.accessibility_name
