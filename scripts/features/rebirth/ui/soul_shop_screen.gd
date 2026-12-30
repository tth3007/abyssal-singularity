class_name SoulShopScreen
extends PanelContainer

signal purchase_requested(id: String)
signal awakening_requested(quote: AwakeningQuote)

const GAP := 6

var _intro: Control
var _heading: Label
var _body: VBoxContainer
var _scroll: ScrollContainer
var _upgrades: VBoxContainer
var _lists: VBoxContainer
var _awakening: AwakeningShop
var _rows: Dictionary[String, SoulUpgradeCard] = {}
var _dividers: Dictionary[String, Control] = {}
var _ids: Array[String] = []


func _ready() -> void:
	theme_type_variation = &"ProgressionPanel"
	size_flags_vertical = SIZE_EXPAND_FILL
	_body = UiParts.stack(self, GAP)
	_intro = Control.new()
	UiParts.page_frame(_body).add_child(_intro)
	_heading = UiParts.page_heading(_intro, preload("res://assets/ui/icons/nav_soul_hall.png"))

	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	_scroll.scroll_deadzone = 8
	UiParts.page_frame(_body, true).add_child(_scroll)
	_lists = UiParts.stack(_scroll, 5)
	_lists.size_flags_horizontal = SIZE_EXPAND_FILL
	_upgrades = UiParts.stack(_lists, 0)
	_upgrades.size_flags_horizontal = SIZE_EXPAND_FILL
	_upgrades.size_flags_vertical = SIZE_SHRINK_BEGIN


func add_awakenings(game: GameManagerNode, config: Dictionary, runes: Array[Dictionary]) -> void:
	if config.is_empty():
		return
	_awakening = AwakeningShop.new()
	_awakening.configure(game, config, runes)
	_awakening.purchase_requested.connect(awakening_requested.emit)
	_lists.add_child(_awakening)


func refresh(view: Dictionary) -> void:
	_heading.text = tr("nav.soul_shop")

	_refresh_cards(view.shop_actions, view.active)
	if _awakening != null:
		_awakening.refresh(view.active, view.awakening.ts)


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
				var divider := HSeparator.new()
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
