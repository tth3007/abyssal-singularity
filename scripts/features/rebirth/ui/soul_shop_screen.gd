class_name SoulShopScreen
extends PanelContainer

signal purchase_requested(id: String)
signal awakening_requested(quote: AwakeningQuote)
signal talent_requested(quote: TalentQuote)
signal respec_requested(quote: TalentQuote)

const TABS := ["shop.basic", "feature.resonance", "feature.formation", "nav.talent"]

var _intro: Control
var _heading: Label
var _body: VBoxContainer
var _scroll: ScrollContainer
var _upgrades: VBoxContainer
var _tabs: ProgressionTabs
var _resonance: AwakeningShop
var _formation: AwakeningShop
var _talent: TalentScreen
var _rows: Dictionary[String, SoulUpgradeCard] = {}
var _dividers: Dictionary[String, Control] = {}
var _ids: Array[String] = []


func _ready() -> void:
	theme_type_variation = &"ProgressionPanel"
	size_flags_vertical = SIZE_EXPAND_FILL
	_body = UiParts.stack(self, 4)
	_intro = Control.new()
	UiParts.page_frame(_body).add_child(_intro)
	_heading = UiParts.page_heading(_intro, preload("res://assets/ui/icons/nav_soul_hall.png"))


func add_awakenings(game: GameManagerNode, config: Dictionary, runes: Array[Dictionary], talents: Dictionary) -> void:
	_scroll = _new_scroll()
	_upgrades = UiParts.stack(_scroll, 0)
	_upgrades.size_flags_horizontal = SIZE_EXPAND_FILL
	var resonance_page := _new_scroll()
	_resonance = AwakeningShop.new()
	_resonance.configure(game, config, runes, AwakeningQuote.Action.PAIR)
	resonance_page.add_child(_resonance)
	var formation_page := _new_scroll()
	_formation = AwakeningShop.new()
	_formation.configure(game, config, runes, AwakeningQuote.Action.FORM)
	formation_page.add_child(_formation)
	var talent_page := _new_scroll()
	_talent = TalentScreen.new()
	_talent.configure(game, talents.nodes)
	talent_page.add_child(_talent)
	_talent.purchase_requested.connect(talent_requested.emit)
	_talent.respec_requested.connect(respec_requested.emit)
	_tabs = ProgressionTabs.new()
	_body.add_child(_tabs)
	_tabs.build(TABS, [_scroll, resonance_page, formation_page, talent_page],
		[0, 0, config.forms.tu_linh.ts, talents.unlock_ts])
	_resonance.purchase_requested.connect(awakening_requested.emit)
	_formation.purchase_requested.connect(awakening_requested.emit)


func _new_scroll() -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.scroll_deadzone = 8
	return scroll


func refresh(view: Dictionary) -> void:
	_heading.text = tr("nav.soul_shop")
	var ts: int = view.awakening.ts
	_tabs.refresh(ts, view.reduced_motion)
	_refresh_cards(view.shop_actions, view.active)
	_resonance.refresh(view.active, ts)
	if not _tabs.is_locked(2):
		_formation.refresh(view.active, ts)
	if _tabs.selected == 3 and not _tabs.is_locked(3):
		_talent.refresh(view.talent, view.active)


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
