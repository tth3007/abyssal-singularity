extends RefCounted

var _failures := PackedStringArray()
var _tree: SceneTree
var _shell: MainShell
var _shop: SoulShopScreen


func run(driver: RefCounted, tree: SceneTree, shell: MainShell, game: GameManagerNode) -> PackedStringArray:
	_tree = tree
	_shell = shell
	_shop = shell._shop
	var locale := TranslationServer.get_locale()
	var viewport := tree.root.size
	var scale := tree.root.content_scale_size
	var wallet := game._state.economy.soul_shards
	var levels := game._state.soul_upgrades.duplicate()
	game._state.economy.soul_shards = BigNumber.parse("12")
	for id: String in ["multiplier", "exponent", "speed", "ascension_gain"]:
		game._state.soul_upgrades[id] = 1 if id in ["exponent", "speed"] else 2
	await driver._click(shell._navigation.tabs[2])
	await _portraits(driver, game)
	await _upgrade_details(driver, game)
	await _pagination(driver, game)
	game._state.economy.soul_shards = wallet
	game._state.soul_upgrades = levels
	tree.root.size = viewport
	tree.root.content_scale_size = scale
	shell._apply_insets(Vector4.ZERO)
	shell._set_language(locale)
	await driver._click(shell._navigation.tabs[0])
	return _failures


func _portraits(driver: RefCounted, game: GameManagerNode) -> void:
	for locale: String in ["en", "vi"]:
		_shell._set_language(locale)
		await _resize(Vector2i(360, 800), Vector4.ZERO)
		_check(_visible_ids().size() == 4 and _shop._pager.visible and _shop._page_label.text == "1/1"
			and _shop._previous.disabled and _shop._next.disabled,
			"Exactly four upgrades fit at 360x800 with a disabled one-page pager. Body %s, intro %s, page %s/%s." %
			[_shop._body.size, _shop._intro.get_combined_minimum_size(), _shop._page_size, _shop._page_count])
		_check_quotes(game)
		_check_bounds()
		await driver._capture("soul-shop-360x800-" + locale)
		await _resize(Vector2i(320, 568), Vector4(0, 24, 0, 48))
		_check(_shop._pager.visible and _visible_ids().size() < 4, "Short safe area must paginate.")
		_check_bounds()
		await driver._capture("soul-shop-320x568-safe-" + locale)
		var reached := _visible_ids()
		for page: int in range(1, _shop._page_count):
			await driver._click(_shop._next)
			_check_bounds()
			reached.append_array(_visible_ids())
		_check(reached == _shop._ids, "Short portrait can reach every upgrade in catalog order.")
		for page: int in range(1, _shop._page_count):
			await driver._click(_shop._previous)
		for size: Vector2i in [Vector2i(320, 640), Vector2i(412, 915)]:
			await _resize(size, Vector4.ZERO)
			_check_bounds()
			_check_quotes(game)


func _upgrade_details(driver: RefCounted, game: GameManagerNode) -> void:
	await _resize(Vector2i(360, 800), Vector4.ZERO)
	var dialog := _shell._dialog._dialog
	var before := game.snapshot()
	var exponent := _shop._rows.exponent
	await driver._click(exponent.action)
	_check(not dialog.visible and game.snapshot() == before, "Disabled price does not open detail or purchase.")
	await driver._click(exponent.detail)
	_check(dialog.visible and dialog._confirm.disabled and dialog._table._rows[2][2] == "—",
		"An unaffordable card still opens a detail with no projected wallet balance.")
	_check(dialog._body.text.contains(_shell.tr("status.insufficient_soul_shards")),
		"The detail explains the disabled purchase.")
	await driver._capture("soul-upgrade-insufficient")
	await driver._click(dialog._close)
	_check(not dialog.visible and not exponent.detail.has_focus() and game.snapshot() == before,
		"Touch close clears card focus and preserves the wallet and upgrade level.")
	await driver._click(_shop._rows.multiplier.detail)
	_check(not dialog._confirm.visible and dialog._table._rows[2][3] == -1
		and not dialog._scroll.get_v_scroll_bar().visible,
		"An affordable detail shows the quoted wallet decrease.")
	await driver._capture("soul-upgrade-detail")
	dialog.confirmed.emit()
	_check(game.snapshot() == before and dialog.visible, "Detail has no spend action.")
	await driver._click(dialog._close)
	await driver._click(_shop._rows.multiplier.action)
	var after := game.snapshot()
	_check(not dialog.visible and after.soul_upgrades.multiplier == before.soul_upgrades.multiplier + 1
		and UiParts.number(after.economy.soul_shards) == "8", "Price tap charges once without opening a dialog.")


func _check_quotes(game: GameManagerNode) -> void:
	for quote: Dictionary in game.ui_snapshot("x1", "soul_shop").shop_actions:
		var card := _shop._rows[quote.id]
		_check(card.action.text.is_empty() and card._price.text == UiParts.localized_number(quote.cost)
			and card.action.disabled != quote.allowed, "Price and disabled state must match the live quote.")
		_check(card._effect.text.contains("→") and card._effect.text.contains(
			UiParts.localized_decimal(String.num(quote.after, 6))), "Card must show the actual next effect.")
	var exponent := _shop._rows.exponent
	_check(exponent._level.text == _shop.tr("shop.capped_level") % [1, 20], "Show the configured level cap.")


func _pagination(driver: RefCounted, game: GameManagerNode) -> void:
	await _resize(Vector2i(360, 800), Vector4.ZERO)
	var view := game.ui_snapshot("x1", "soul_shop")
	var extra: Dictionary = view.shop_actions[0].duplicate()
	extra.id = "pagination_fixture"
	view.shop_actions.append(extra)
	_shop.refresh(view)
	await _tree.process_frame
	await _tree.process_frame
	var pager_rect := _shop._pager.get_global_rect()
	_check(_shop._page_label.text == "1/2" and _shop._previous.disabled and _visible_ids().size() == 4,
		"A five-item fixture shows four cards and a centered first-page pager.")
	await driver._capture("soul-shop-pagination-fixture")
	await driver._click(_shop._next)
	_check(_visible_ids() == ["pagination_fixture"] and _shop._page_label.text == "2/2"
		and _shop._next.disabled and _shop._pager.get_global_rect() == pager_rect,
		"The last page has the final upgrade and the pager stays fixed.")
	await driver._click(_shop._previous)
	_check(_visible_ids().size() == 4, "The previous arrow returns to the first page.")
	var capped: Dictionary = view.shop_actions[1]
	capped.merge({"level": capped.cap, "allowed": false, "maxed": true, "cost": {}}, true)
	_shop.refresh(view)
	var card := _shop._rows.exponent
	_check(card.action.disabled and card._price.text == "—" and not card._effect.text.contains("→")
		and card.action.accessibility_description.contains(_shop.tr("status.maxed")),
		"Maxed cards show their current effect and disable purchases with an accessible reason.")


func _resize(viewport: Vector2i, insets: Vector4) -> void:
	_tree.root.size = viewport
	_tree.root.content_scale_size = viewport
	await _tree.process_frame
	_shell._apply_insets(insets)
	for frame: int in 4:
		await _tree.process_frame


func _check_bounds() -> void:
	var list_rect := _shop._scroll.get_global_rect().grow(1.0)
	for id: String in _visible_ids():
		var card := _shop._rows[id]
		_check(is_equal_approx(card._level.get_global_rect().position.x - card._title.get_global_rect().end.x, 5.0)
			and is_equal_approx(card._title.get_global_rect().get_center().y, card._level.get_global_rect().get_center().y)
			and UiParts.text_width(card._title, card._title.get_theme_font_size(&"font_size")) <= card._title.size.x + 0.5,
			"Upgrade title and level must fit on one line with a small fixed gap.")
		_check(absf(_shop._heading.get_parent().get_global_rect().get_center().x
			- _shop._intro.get_global_rect().get_center().x) <= 0.5, "Soul Hall centers the complete icon and title.")
		_check(list_rect.encloses(card.get_global_rect()) and card.get_global_rect().grow(1.0)
			.encloses(card.action.get_global_rect()) and card.action.size.y >= 48,
			"Every visible card and purchase target must fit inside the shop.")
	if _shop._pager.visible:
		var pager := _shop._pager.get_global_rect()
		_check(pager.position.y >= list_rect.end.y - 1.0 and
			pager.end.y <= _shell._navigation.get_global_rect().position.y, "Pager stays outside the list.")


func _visible_ids() -> Array[String]:
	return _shop._ids.filter(func(id: String) -> bool: return _shop._rows[id].is_visible_in_tree())


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


static func check_locked_tabs(driver: RefCounted, shell: MainShell) -> void:
	for index: int in [1, 2]:
		var tab := shell._navigation.tabs[index] as FooterTab
		await driver._click(tab)
		var lock_key := "resonance.locked" if index == 1 else "shop.locked"
		driver._check(tab.visible and tab.disabled and tab._seal._state == SealOverlay.State.SEALED
			and shell._runes.visible and not shell._shop.visible and not shell._resonance.visible
			and tab.get_global_rect().encloses(tab._seal.get_global_rect())
			and tab.accessibility_description.contains(shell.tr(lock_key))
			and tab.accessibility_description.contains(shell.tr("status.sealed")),
			"Both locked footer tabs must remain visible, explain the gate and keep Runes open.")

	for destination: String in ["soul_shop", "resonance"]:
		shell._section = destination
		shell._refresh()
		driver._check(shell._section == "runes" and shell._runes.visible,
			"Stale %s selection must fall back to Runes." % destination)


static func footer_rects(shell: MainShell) -> Array[Rect2]:
	var rects: Array[Rect2] = []
	for tab: Button in shell._navigation.tabs:
		rects.append(tab.get_global_rect())
	return rects


static func check_unlocked_tabs(driver: RefCounted, shell: MainShell, locked_rects: Array[Rect2]) -> void:
	for index: int in locked_rects.size():
		var tab := shell._navigation.tabs[index] as FooterTab
		driver._check(not tab.disabled and tab._seal._state == SealOverlay.State.OPEN and tab.get_global_rect() == locked_rects[index],
			"First Rebirth must unlock the footer in place.")
