class_name SoulShopScreen
extends PanelContainer

signal purchase_requested(id: String)
signal awakening_requested(quote: AwakeningQuote)

var _body: VBoxContainer
var _scroll: ScrollContainer
var _upgrades: VBoxContainer
var _resonance: AwakeningShop
var _formation: AwakeningShop
var _pair_heading: OrnamentalTextSeparator
var _form_heading: OrnamentalTextSeparator
var _rows: Dictionary[String, SoulUpgradeCard] = {}
var _dividers: Dictionary[String, Control] = {}
var _ids: Array[String] = []
var _game: GameManagerNode
var _config: Dictionary
var _runes: Array[Dictionary]


func configure(game: GameManagerNode, config: Dictionary, runes: Array[Dictionary]) -> void:
	_game = game
	_config = config
	_runes = runes


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_PASS
	add_theme_stylebox_override(&"panel", StyleBoxEmpty.new())
	size_flags_vertical = SIZE_EXPAND_FILL
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_RESERVE
	_scroll.follow_focus = true
	_scroll.scroll_deadzone = 8
	add_child(_scroll)
	_body = UiParts.stack(_scroll, 0)
	_body.size_flags_horizontal = SIZE_EXPAND_FILL
	_upgrades = UiParts.stack(_body, 0)
	_pair_heading = OrnamentalTextSeparator.new()
	_body.add_child(_pair_heading)
	_resonance = AwakeningShop.new()
	_body.add_child(_resonance)
	_resonance.configure(_game, _config, _runes, AwakeningQuote.Action.PAIR)
	_form_heading = OrnamentalTextSeparator.new()
	_body.add_child(_form_heading)
	_formation = AwakeningShop.new()
	_body.add_child(_formation)
	_formation.configure(_game, _config, _runes, AwakeningQuote.Action.FORM)
	_resonance.purchase_requested.connect(awakening_requested.emit)
	_formation.purchase_requested.connect(awakening_requested.emit)


func refresh(view: Dictionary) -> void:
	var ts: int = view.awakening.ts
	_pair_heading.label.text = tr("shop.unlock_pairs")
	_form_heading.label.text = tr("shop.unlock_forms")
	_refresh_cards(view.shop_actions, view.active)
	_resonance.refresh(view.active, ts)
	_formation.refresh(view.active, ts)


func _refresh_cards(upgrades: Array, enabled: bool) -> void:
	var ids: Array[String] = []
	for upgrade: Dictionary in upgrades:
		var id: String = upgrade.id
		ids.append(id)
		if not _rows.has(id):
			var card := SoulUpgradeCard.new()
			card.name = id
			card.upgrade_id = id
			card.pressed.connect(func() -> void: purchase_requested.emit(id))
			if not _rows.is_empty():
				var divider := UiParts.diamond_rule()
				_upgrades.add_child(divider)
				_dividers[id] = divider
			_upgrades.add_child(card)
			_rows[id] = card
		_rows[id].refresh(upgrade, enabled)
	if ids != _ids:
		for id: String in _ids:
			if not ids.has(id):
				var obsolete := _rows[id]
				_upgrades.remove_child(obsolete)
				obsolete.queue_free()
				_rows.erase(id)
				if _dividers.has(id):
					_upgrades.remove_child(_dividers[id])
					_dividers[id].queue_free()
					_dividers.erase(id)
		for index: int in ids.size():
			if _dividers.has(ids[index]):
				_upgrades.move_child(_dividers[ids[index]], -1)
			_upgrades.move_child(_rows[ids[index]], -1)
		_ids = ids
