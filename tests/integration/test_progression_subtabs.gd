extends RefCounted

var _driver: RefCounted
var _tree: SceneTree
var _shell: MainShell
var _game: GameManagerNode
var _screen: AwakeningScreen
var _dialog: PresentationDialog


func bind(driver: RefCounted, tree: SceneTree, shell: MainShell, game: GameManagerNode) -> void:
	_driver = driver
	_tree = tree
	_shell = shell
	_game = game
	_screen = shell._awakening
	_dialog = shell._dialog._dialog


func check_locked_tabs() -> void:
	# A migrated total can exceed the current-cycle unlock thresholds.
	_game._state.rebirth_count = 12
	_game.state_changed.emit()
	for size: Vector2i in [Vector2i(360, 800), Vector2i(320, 568)]:
		_tree.root.size = size
		_tree.root.content_scale_size = size
		for locale: String in ["en", "vi"]:
			_shell._set_language(locale)
			await _driver._tap(_shell._navigation.tabs[1])
			await _driver._tap(_screen._tabs[1])
			_check_locked(_screen._subtabs, 1)
			_driver._check(not _screen._formation._selector.is_visible_in_tree() and not _dialog.visible,
				"A locked Formation tab exposes no chooser or popup.")
			if size.x == 360 and locale == "vi":
				await _driver._capture("awakening-formation-locked")
			await _driver._tap(_screen._tabs[2])
			_check_locked(_screen._subtabs, 2)
			_driver._check(not _screen._refinement._comparison.is_visible_in_tree(),
				"A locked Refinement tab exposes no comparison.")
			if size.x == 360 and locale == "vi":
				await _driver._capture("awakening-refinement-locked")
			await _driver._tap(_shell._navigation.tabs[2])
			await _driver._tap(_shell._shop._tabs.buttons[2])
			_check_locked(_shell._shop._tabs, 2)
			_driver._check(not _shell._shop._formation.is_visible_in_tree() and not _dialog.visible,
				"The locked Soul Hall Formation tab exposes no quotes or popup.")
			if size.x == 360 and locale == "vi":
				await _driver._capture("soul-shop-formation-locked")
	_tree.root.size = Vector2i(360, 800)
	_tree.root.content_scale_size = _tree.root.size
	_game._state.rebirth_count = 1
	_game.state_changed.emit()
	await _driver._tap(_shell._navigation.tabs[1])
	await _driver._tap(_screen._tabs[0])


func _check_locked(tabs: ProgressionTabs, index: int) -> void:
	var label := tabs.requirement
	var inner := label.get_parent() as Control
	var frame := inner.get_parent() as Control
	var expected := _shell.tr("awakening.unlock_requirement") + "\n" \
		+ _shell.tr("awakening.unlock_cycle") % tabs._gates[index]
	_driver._check(tabs.selected == index and tabs.buttons[index].button_pressed and not tabs.buttons[index].disabled
		and tabs.is_locked(index) and tabs._captions[index].theme_type_variation == &"MutedLabel"
		and tabs._captions[index].get_parent().get_child_count() == 1 and label.is_visible_in_tree()
		and label.text == expected and not tabs._pages[index].is_visible_in_tree(),
		"Real subtab input reveals only the localized two-line cycle lock.")
	_driver._check(frame.get_global_rect().grow(-5.0).encloses(label.get_global_rect())
		and label.get_global_rect().get_center().distance_to(frame.get_global_rect().get_center()) <= 1.0
		and label.get_theme_color(&"font_color") == label.get_theme_color(&"danger", &"ShellTokens"),
		"The same red lock copy is centered with padding on all sides.")


func check_refinement_layout(page: RefinementScreen) -> void:
	for size: Vector2i in [Vector2i(320, 568), Vector2i(320, 712), Vector2i(360, 800)]:
		_tree.root.size = size
		_tree.root.content_scale_size = size
		for locale: String in ["en", "vi"]:
			_shell._set_language(locale)
			for frame: int in 4:
				await _tree.process_frame
			var view := _shell._scroll.get_global_rect()
			var detail := page._buy.get_parent() as Control
			var bounds := page._buy.get_global_rect()
			var scroll_visible := _shell._scroll.get_v_scroll_bar().visible
			var hint := page._note.get_parent() as OrnamentalTextSeparator
			if size.y >= 712:
				_driver._check(view.encloses(bounds) and view.encloses(hint.get_global_rect()) and not scroll_visible,
					"At normal portrait height the TS6 buy target fits without scrolling.")
			_driver._check(bounds.size.y >= 44 and detail.get_global_rect().encloses(bounds)
				and page._requirement.get_global_rect().end.y <= bounds.position.y,
				"At narrow widths the live requirement and buy target do not overlap.")
			_driver._check(hint.get_child_count() == 3 and page._note.text == _shell.tr("awakening.refinement_dormant")
				and hint.get_global_rect().position.y >= bounds.end.y
				and absf(hint.get_global_rect().get_center().x - page._note.get_global_rect().get_center().x) <= 1.0,
				"The localized Ascension hint is centered outside the detail with two shared rules.")
			for row: Array in page._comparison._cells:
				for cell: Label in row:
					var font_size := cell.get_theme_font_size(&"font_size")
					var fits := UiParts.text_width(cell, font_size) <= cell.size.x + 1
					var wrapped := cell.autowrap_mode != TextServer.AUTOWRAP_OFF \
						and cell.get_line_count() == cell.get_visible_line_count()
					_driver._check(fits or wrapped,
						"Comparison at %s (%s) fits %s at %d px in %.1f px." % [size, locale, cell.text, font_size, cell.size.x])


func check_relock_after_refresh() -> void:
	await _driver._tap(_shell._navigation.tabs[1])
	await _driver._tap(_screen._tabs[1])
	await _driver._tap(_screen._formation._selector)
	_driver._check(_dialog.visible, "An open Formation tab can launch its chooser.")
	_game._state.rebirth_count = 12
	_game._state.awakening.ts = 1
	_game.state_changed.emit()
	await _tree.process_frame
	_check_locked(_screen._subtabs, 1)
	_driver._check(not _dialog.visible, "Lowering the authoritative cycle below the gate dismisses the stale chooser.")
	await _driver._tap(_shell._navigation.tabs[2])
	_check_locked(_shell._shop._tabs, 2)


func check_formation_prices() -> void:
	await _driver._tap(_shell._navigation.tabs[2])
	await _driver._tap(_shell._shop._tabs.buttons[2])
	var price := _shell._shop.find_child("Buy_luan_chuyen", true, false) as Button
	var later := _shell._shop.find_child("Buy_ngung_hon", true, false) as Button
	var ts3 := _game.snapshot()
	await _driver._tap(price)
	_driver._check(price.disabled and price.text == "3" and later.disabled and later.text == "6"
		and _game.snapshot() == ts3 and not _dialog.visible,
		"Opening the TS3 shop tab keeps each paid form gated with its own price.")
	_driver._checkpoint(5)
	await _driver._capture("soul-shop-formation")
	var balance := _game._state.economy.soul_shards
	await _driver._tap(price)
	_driver._check(later.disabled and not _dialog.visible
		and _game.snapshot().awakening.purchased_forms == ["luan_chuyen"]
		and _game._state.economy.soul_shards.compare(balance.sub(BigNumber.parse("3"))) == 0,
		"Luân Chuyển charges its exact TS5 price while Ngưng Hồn stays gated.")


func check_refinement_requirement(page: RefinementScreen, current: int, next: int, color: StringName) -> void:
	var detail := page._buy.get_parent() as Control
	_driver._check(page._requirement.text == _shell.tr("awakening.ascension_gate") % [current, next]
		and page._requirement.get_theme_color(&"font_color") == page.get_theme_color(color, &"ShellTokens"),
		"Ascension requirements display the live values and correct status color.")
	_driver._check(page._buy.size.x < detail.size.x and page._buy.size.y >= 44
		and absf(page._buy.get_global_rect().get_center().x - detail.get_global_rect().get_center().x) <= 1.0,
		"The compact Refinement button is centered and keeps a 44px touch height.")
	if current == 0 and next == 2:
		var caption := page._comparison._cells[1][0] as Label
		var note := _shell.tr("awakening.refinement_dormant")
		_driver._check(caption.tooltip_text.contains(note) and caption.accessibility_description == note
			and page._comparison._cells[1][0].get_parent().get_child_count() == 3,
			"The dormant condition remains available through the gain cell, without adding copy to the table.")



func check_rebirth_core() -> void:
	var energy := _shell._runes._orbit._energy
	var core := _shell._runes._orbit._core
	_driver._fund("1e65")
	_driver._check(not _game.preview_rebirth().ok and energy._core_texture() == RuneOrbitEnergy.CORE
		and core.accessibility_name == _shell.tr("awakening.requirements"),
		"Enough Essence alone keeps the crystal intact when another MVP2 Rebirth requirement is missing.")
	_driver._open_runes()
	_driver._check(_game.preview_rebirth().ok and energy._core_texture() == RuneOrbitEnergy.CORE_READY
		and core.accessibility_name == _shell.tr("action.rebirth"),
		"The exact eligible live quote switches to the ready icon and enables the Rebirth presentation.")
	await _driver._capture("rebirth-core-ready")
	_game._state.reduced_motion = true
	_game.state_changed.emit()
	_driver._check(not energy.is_processing() and energy._core_texture() == RuneOrbitEnergy.CORE_READY,
		"Reduced motion preserves the static ready icon through the same core draw path.")
	_game._state.reduced_motion = false
	_driver._fund("1")
	check_core_cleared()
	_driver._fund("1e65")


func check_core_cleared() -> void:
	var energy := _shell._runes._orbit._energy
	_driver._check(not _game.preview_rebirth().ok and energy._core_texture() == RuneOrbitEnergy.CORE,
		"The normal crystal returns immediately when eligibility is lost or Rebirth commits.")


func check_later_gates() -> void:
	await _driver._tap(_shell._navigation.tabs[0])
	_driver._checkpoint(2)
	await _driver._tap(_shell._runes._orbit._core)
	var rows := _shell._dialog._requirements._rows
	_driver._check(rows[2].caption.text.contains("2") and rows[3].amounts.text == "1 / 2",
		"Third Rebirth shows its subset Ascension and default-pair conditions.")
	await _driver._tap(_dialog._close)
	_driver._checkpoint(3)
	await _driver._tap(_shell._runes._orbit._core)
	_driver._check(rows[3].caption.text == _shell.tr("awakening.requirement.form"),
		"Fourth Rebirth shows a formation condition from its live quote.")
	await _driver._tap(_dialog._close)
