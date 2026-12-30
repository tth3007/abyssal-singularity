class_name AwakeningShop
extends VBoxContainer

signal purchase_requested(quote: AwakeningQuote)

var _game: GameManagerNode
var _items: Array[Dictionary] = []
var _heading: Label


func configure(game: GameManagerNode, config: Dictionary, runes: Array[Dictionary]) -> void:
	_game = game
	var entries := {}
	for entry: Dictionary in runes:
		entries[entry.id] = entry
	var category := UiParts.page_frame(self)
	_heading = UiParts.label("", 15)
	_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	category.add_child(_heading)
	for definition: Dictionary in game.ui_catalog().resonance_pairs:
		var id: String = definition.id
		var pair: Dictionary = config.pairs[id]
		if pair.price > 0:
			var first: Dictionary = entries[definition.rune_ids[0]]
			var second: Dictionary = entries[definition.rune_ids[1]]
			_add_item(AwakeningQuote.Action.PAIR, id, pair, [first, second], first.icon)
	for id: String in config.forms:
		var form: Dictionary = config.forms[id]
		if form.price > 0:
			_add_item(AwakeningQuote.Action.FORM, id, form, [], AwakeningDisplay.FORM_ICONS[id])


func _add_item(action: AwakeningQuote.Action, id: String, info: Dictionary, runes: Array,
		texture: Texture2D) -> void:
	add_child(HSeparator.new())
	var row := UiParts.row(self)
	row.custom_minimum_size.y = AwakeningDisplay.ROW_HEIGHT
	row.add_child(UiParts.icon(texture, 30))
	var copy := UiParts.stack(row, 0)
	copy.size_flags_horizontal = SIZE_EXPAND_FILL
	copy.size_flags_vertical = SIZE_SHRINK_CENTER
	var title := UiParts.label("", 14)
	copy.add_child(title)
	title.clip_text = true
	title.resized.connect(func() -> void: UiParts.fit_text(title, title.text, 14))
	var gate := UiParts.label("", 12, true)
	copy.add_child(gate)
	var price := UiParts.button("")
	price.name = "Buy_" + id
	price.custom_minimum_size = Vector2(72, 44)
	price.size_flags_vertical = SIZE_SHRINK_CENTER
	price.theme_type_variation = &"ShopPrice"
	row.add_child(price)
	var item := {"action": action, "id": id, "info": info, "runes": runes,
		"title": title, "gate": gate, "price": price, "quote": null}
	price.pressed.connect(func() -> void: purchase_requested.emit(item.quote))
	_items.append(item)


func refresh(active: bool, ts: int) -> void:
	_heading.text = tr("layer.awakening")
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
		gate.text = tr("awakening.owned") if owned else AwakeningDisplay.gate(item.info.ts)
		gate.modulate = Color.WHITE if ts >= item.info.ts else Color("#d0aadb")
		var price := item.price as Button
		AwakeningDisplay.price(price, quote, active)
		if owned:
			price.text = "✓"
			price.icon = null
			price.accessibility_name = tr("awakening.owned")
			price.tooltip_text = price.accessibility_name
