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
	var wallet := game._state.economy.soul_shards
	var levels := game._state.soul_upgrades.duplicate()
	game._state.economy.soul_shards = BigNumber.parse("12")
	for id: String in ["multiplier", "exponent", "speed", "ascension_gain"]:
		game._state.soul_upgrades[id] = 1 if id in ["exponent", "speed"] else 2
	await driver._click(shell._navigation.tabs[1])

	await _portraits(driver, game)
	await _resize(Vector2i(320, 568), Vector4.ZERO)
	_shop._scroll.scroll_vertical = 0
	await _tree.process_frame
	var before_drag := game.snapshot()
	await driver._swipe_from(_shell._awakening._title.get_global_rect().get_center())
	_check(_shop._scroll.scroll_vertical > 0 and game.snapshot() == before_drag,
		"Swiping the Soul Hall heading outside its list pans the list without purchasing.")
	_shop._scroll.scroll_vertical = 0
	await _purchase_targets(driver, game)
	await _capped(game)
	game._state.economy.soul_shards = wallet
	game._state.soul_upgrades = levels
	tree.root.size = viewport
	tree.root.content_scale_size = Vector2i(320, 568)
	shell._apply_insets(Vector4.ZERO)
	shell._set_language(locale)
	await driver._click(shell._navigation.tabs[0])
	return _failures


func _portraits(driver: RefCounted, game: GameManagerNode) -> void:
	for locale: String in ["en", "vi"]:
		_shell._set_language(locale)
		for size: Vector2i in [Vector2i(320, 568), Vector2i(360, 800), Vector2i(412, 915)]:
			var insets := Vector4(0, 24, 0, 48) if size.x == 320 else Vector4.ZERO
			await _resize(size, insets)
			_check(_visible_ids().size() == 4 and _shell._awakening._subtabs.buttons[0].button_pressed
				and _shell._awakening._subtabs.buttons.size() == 4
				and _shell._awakening._subtabs.buttons[0].accessibility_name == _shop.tr("nav.soul_shop")
				and _shell._awakening._subtabs.buttons[1].accessibility_name == _shop.tr("feature.resonance")
				and _shell._awakening._subtabs.buttons[2].accessibility_name == _shop.tr("feature.formation")
				and _shell._awakening._subtabs.buttons[3].accessibility_name == _shop.tr("feature.refinement"),
				"Four original upgrades plus unlock purchases share the Soul Hall tab of Rebirth.")
			_check_quotes(game)
			await _check_bounds(size.y - insets.y - insets.w < 500)
			if size.x == 360:
				await driver._capture("soul-shop-360x800-" + locale)


func _purchase_targets(driver: RefCounted, game: GameManagerNode) -> void:
	await _resize(Vector2i(360, 800), Vector4.ZERO)
	var dialog := _shell._dialog._dialog
	game._state.economy.soul_shards = BigNumber.parse("4")
	game.state_changed.emit()
	var before := game.snapshot()
	var exponent := _shop._rows.exponent
	await driver._click(exponent.action)
	_check(not dialog.visible and game.snapshot() == before, "Disabled price does not open detail or purchase.")
	for id: String in ["exponent", "multiplier"]:
		var card := _shop._rows[id]
		await driver._click_at(card._title.get_global_rect().get_center())
		_check(not dialog.visible and game.snapshot() == before,
			"Tapping an item leaves its quote inline without spending or opening a popup.")
	await driver._click(_shop._rows.multiplier.action)
	var after := game.snapshot()
	await driver._click(_shop._rows.multiplier.action)
	_check(game.snapshot() == after and _shop._rows.multiplier.action.disabled, "Repeated tap cannot spend after the wallet drops below the new price.")
	_check(not dialog.visible and after.soul_upgrades.multiplier == before.soul_upgrades.multiplier + 1
		and UiParts.number(after.economy.soul_shards) == "0", "Price tap charges once without opening a dialog.")


func _check_quotes(game: GameManagerNode) -> void:
	for quote: Dictionary in game.ui_snapshot("x1", "soul_shop").shop_actions:
		var card := _shop._rows[quote.id]
		_check(card.action.text.is_empty() and card._price.text == UiParts.localized_number(quote.cost)
			and card.action.disabled != quote.allowed, "Price and disabled state must match the live quote.")
		_check(card._effect.text.contains("→") and card._effect.text.contains(
			UiParts.coefficient_number(quote.after, quote.effect == "exponent")), "Card must show the actual next effect.")
	var exponent := _shop._rows.exponent
	_check(exponent._level.text == _shop.tr("shop.capped_level") % [1, 20], "Show the configured level cap.")


func _capped(game: GameManagerNode) -> void:
	var view := game.ui_snapshot("x1", "soul_shop")
	var capped: Dictionary = view.shop_actions[1]
	capped.merge({"level": capped.cap, "allowed": false, "maxed": true, "cost": {}}, true)
	_shop.refresh(view)
	var card := _shop._rows.exponent
	_check(card.action.disabled and card._price.text == "MAX" and not card._effect.text.contains("→")
		and card.action.accessibility_description.contains(_shop.tr("status.maxed")),
		"Maxed cards show their current effect and disable purchases with an accessible reason.")


func _resize(viewport: Vector2i, insets: Vector4) -> void:
	_tree.root.size = viewport
	_tree.root.content_scale_size = Vector2i(320, 568)
	await _tree.process_frame
	_shell._apply_insets(insets)
	for frame: int in 4:
		await _tree.process_frame


func _check_bounds(short_safe_area: bool) -> void:
	var scrollbar := _shop._scroll.get_v_scroll_bar()
	_check(_shop._resonance.is_visible_in_tree() and _shop._formation.is_visible_in_tree(),
		"Unified shop exposes all purchase groups in one scroll.")
	var list_rect := _shop._scroll.get_global_rect().grow(1.0)
	for id: String in _visible_ids():
		var card := _shop._rows[id]
		_check(is_equal_approx(card._level.get_global_rect().position.x - card._title.get_global_rect().end.x, 5.0)
			and absf(card._title.get_global_rect().get_center().y - card._level.get_global_rect().get_center().y) <= 0.5
			and UiParts.text_width(card._title, card._title.get_theme_font_size(&"font_size")) <= card._title.size.x + 0.5,
			"Upgrade title and level must fit on one line with a small fixed gap: %s %s %s gap=%s center=%s width=%s/%s" % [id, TranslationServer.get_locale(), _tree.root.size, card._level.get_global_rect().position.x - card._title.get_global_rect().end.x, card._title.get_global_rect().get_center().y-card._level.get_global_rect().get_center().y, UiParts.text_width(card._title, card._title.get_theme_font_size(&"font_size")), card._title.size.x])
		_check(_shell._awakening._subtabs._compact_title.visible if _shell._awakening._subtabs._compact_title.is_visible_in_tree() else
			absf(_shell._awakening._title.get_parent().get_global_rect().get_center().x
			- _shop.get_global_rect().get_center().x) <= 1.0, "Rebirth centers the complete icon and title.")
		if scrollbar.visible:
			_shop._scroll.ensure_control_visible(card)
			await _tree.process_frame
		_check(list_rect.encloses(card.get_global_rect()) and card.get_global_rect().grow(1.0)
			.encloses(card.action.get_global_rect()) and card.action.size.y >= 44 and card.size.y == 56,
			"Every card can come fully into view with its original row height and purchase target.")
	_shop._scroll.scroll_vertical = 0


func _visible_ids() -> Array[String]:
	return _shop._ids.filter(func(id: String) -> bool: return _shop._rows[id].is_visible_in_tree())


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


static func check_locked_tabs(driver: RefCounted, shell: MainShell) -> void:
	for index: int in [1, 2, 3, 4]:
		var tab := shell._navigation.tabs[index] as FooterTab
		await driver._click(tab)
		var lock_key: String = "awakening.locked" if index == 1 else ShellNavigation.SECTIONS[index] + ".locked"
		driver._check(tab.visible and tab.disabled and tab._seal._state == SealOverlay.State.SEALED
			and shell._runes.visible and not shell._shop.is_visible_in_tree() and not shell._awakening.visible
			and tab.get_global_rect().encloses(tab._seal.get_global_rect())
			and tab.accessibility_description.contains(shell.tr(lock_key))
			and tab.accessibility_description.contains(shell.tr("status.sealed")),
			"All locked footer tabs must remain visible, explain the gate and keep Runes open.")

	for destination: String in ["soul_shop", "awakening"]:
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
		var locked: bool = index >= 2
		driver._check(tab.disabled == locked and (tab._seal._state == SealOverlay.State.SEALED) == locked
			and tab.get_global_rect() == locked_rects[index],
			"First Rebirth unlocks the hall and Awakening in place, keeping Singularity sealed.")
