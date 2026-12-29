class_name SoulShopScreen
extends PanelContainer

signal purchase_requested(id: String)
signal detail_requested(id: String)

const MAX_CARDS := 4
const GAP := 6

var _intro: HBoxContainer
var _heading: Label
var _body: VBoxContainer
var _scroll: ScrollContainer
var _upgrades: VBoxContainer
var _pager: HBoxContainer
var _previous: Button
var _next: Button
var _page_label: Label
var _rows: Dictionary[String, SoulUpgradeCard] = {}
var _dividers: Dictionary[String, Control] = {}
var _ids: Array[String] = []
var _page := 0
var _page_size := MAX_CARDS
var _page_count := 1


func _ready() -> void:
	theme_type_variation = &"ProgressionPanel"
	size_flags_vertical = SIZE_EXPAND_FILL
	_body = UiParts.stack(self, GAP)
	_intro = UiParts.row(_body, 8)
	UiParts.nebula_heading(_intro)
	_intro.add_child(UiParts.icon(preload("res://assets/ui/concept/hall.png"), 38))
	var headings := UiParts.stack(_intro, 1)
	headings.size_flags_horizontal = SIZE_EXPAND_FILL
	headings.size_flags_vertical = SIZE_SHRINK_CENTER
	_heading = UiParts.wrapped("", 24)
	_heading.theme_type_variation = &"GildedHeading"
	headings.add_child(_heading)

	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	_scroll.scroll_deadzone = 8
	_body.add_child(_scroll)
	_upgrades = UiParts.stack(_scroll, GAP)
	_upgrades.size_flags_horizontal = SIZE_EXPAND_FILL
	_upgrades.size_flags_vertical = SIZE_EXPAND_FILL
	_build_pager()
	_body.resized.connect(_queue_layout)
	_intro.resized.connect(_queue_layout)


func _build_pager() -> void:
	_pager = UiParts.row(_body, GAP)
	_pager.alignment = BoxContainer.ALIGNMENT_CENTER
	_previous = UiParts.button("‹")
	_next = UiParts.button("›")
	for button: Button in [_previous, _next]:
		button.theme_type_variation = &"ProgressionAction"
		button.add_theme_font_size_override(&"font_size", 24)
	_previous.pressed.connect(_turn_page.bind(-1))
	_next.pressed.connect(_turn_page.bind(1))
	_page_label = UiParts.label("", 16)
	_page_label.custom_minimum_size.x = 64
	_page_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pager.add_child(_previous)
	_pager.add_child(_page_label)
	_pager.add_child(_next)


func refresh(view: Dictionary) -> void:
	_heading.text = tr("nav.soul_shop")

	_previous.accessibility_name = tr("shop.previous_page")
	_next.accessibility_name = tr("shop.next_page")
	_refresh_cards(view.shop_actions, view.active)
	_update_layout()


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
			card.detail_requested.connect(func() -> void: detail_requested.emit(id))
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


func _queue_layout() -> void:
	_update_layout.call_deferred()


func _update_layout() -> void:
	if not is_visible_in_tree() or _body.size.y <= 0.0:
		return
	var height := _body.size.y - _intro.get_combined_minimum_size().y - _pager.get_combined_minimum_size().y - 2 * GAP
	var first := _page * _page_size
	_page_size = _capacity(height)
	_page_count = maxi(1, ceili(float(_ids.size()) / _page_size))
	_page = mini(floori(float(first) / _page_size), _page_count - 1)
	_show_page()


func _capacity(height: float) -> int:
	return clampi(floori((height + 2 * GAP + 7) / (SoulUpgradeCard.HEIGHT + 2 * GAP + 7)), 1, MAX_CARDS)


func _turn_page(delta: int) -> void:
	_page = clampi(_page + delta, 0, _page_count - 1)
	_scroll.scroll_vertical = 0
	_show_page()
	var current := get_viewport().gui_get_focus_owner()
	if current == _previous and _previous.disabled:
		_next.grab_focus()
	elif current == _next and _next.disabled:
		_previous.grab_focus()


func _show_page() -> void:
	var first := _page * _page_size
	var fill := _page_size == MAX_CARDS and _ids.size() - first >= MAX_CARDS
	for index: int in _ids.size():
		var card := _rows[_ids[index]]
		card.visible = index >= first and index < first + _page_size
		if _dividers.has(_ids[index]):
			_dividers[_ids[index]].visible = card.visible and index > first
		card.size_flags_vertical = SIZE_EXPAND_FILL if fill else SIZE_FILL
	_previous.disabled = _page == 0
	_next.disabled = _page == _page_count - 1
	_page_label.text = "%d/%d" % [_page + 1, _page_count]
