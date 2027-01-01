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
		_tree.root.content_scale_size = Vector2i(320, 568)
		for locale: String in ["en", "vi"]:
			_shell._set_language(locale)
			await _driver._tap(_shell._navigation.tabs[1])
			await _driver._tap(_shell._awakening._tabs[0])
			await _driver._tap(_screen._tabs[1])
			_check_locked(_screen._subtabs, 2)
			_driver._check(not _screen._formation._selector.is_visible_in_tree() and not _dialog.visible,
				"A locked Formation tab exposes no chooser or popup.")
			if size.x == 360 and locale == "vi":
				await _driver._capture("awakening-formation-locked")
			await _driver._tap(_screen._tabs[2])
			_check_locked(_screen._subtabs, 3)
			_driver._check(not _screen._refinement._comparison.is_visible_in_tree(),
				"A locked Refinement tab exposes no comparison.")
			if size.x == 360 and locale == "vi":
				await _driver._capture("awakening-refinement-locked")
			await _driver._tap(_shell._navigation.tabs[1])

			_driver._check(_shell._shop._formation.find_child("Buy_luan_chuyen", true, false).disabled, "A locked formation purchase stays disabled in the unified shop.")
			_driver._check(_shell._shop._formation.is_visible_in_tree() and not _dialog.visible,
				"The locked Soul Hall Formation tab exposes no quotes or popup.")
			if size.x == 360 and locale == "vi":
				await _driver._capture("soul-shop-formation-locked")
	_tree.root.size = Vector2i(360, 800)
	_tree.root.content_scale_size = Vector2i(320, 568)
	_game._state.rebirth_count = 1
	_game.state_changed.emit()
	await _driver._tap(_shell._navigation.tabs[1])
	await _driver._tap(_shell._awakening._tabs[0])
	await _driver._tap(_screen._tabs[0])


func _check_locked(tabs: ProgressionTabs, index: int) -> void:
	var button := tabs.buttons[index]
	var expected := _shell.tr("awakening.unlock_cycle") % tabs._gates[index]
	var first := tabs.buttons[0]
	for i: int in tabs.buttons.size():
		var tile := tabs.buttons[i]
		var style := tile.get_theme_stylebox(&"disabled" if tile.disabled else &"normal") as StyleBoxTexture
		var caption := tabs._captions[i].get_global_rect()
		var painted := tile.get_global_rect().grow_individual(style.expand_margin_left, style.expand_margin_top, style.expand_margin_right, style.expand_margin_bottom)
		_driver._check(painted.encloses(caption) and painted.end.y - caption.end.y >= 6,
			"Icon tab caption has a positive bottom inset from its painted border.")
	_driver._check(absf(button.size.x - first.size.x) <= 1.0 and is_equal_approx(button.size.y, first.size.y) and is_equal_approx(button.get_global_rect().get_center().y, first.get_global_rect().get_center().y)
		and (button.get_theme_stylebox(&"disabled") as StyleBoxTexture).expand_margin_top == (first.get_theme_stylebox(&"normal") as StyleBoxTexture).expand_margin_top, "Locked subtab geometry matches open subtab: %s / %s, margins %s / %s" % [button.size, first.size, (button.get_theme_stylebox(&"disabled") as StyleBoxTexture).expand_margin_top, (first.get_theme_stylebox(&"normal") as StyleBoxTexture).expand_margin_top])
	_driver._check(tabs.selected != index and not button.button_pressed and button.disabled
		and tabs.is_locked(index) and tabs._captions[index].theme_type_variation == &"MutedLabel"
		and tabs._seals[index]._state == SealOverlay.State.SEALED
		and button.accessibility_description.contains(expected) and not tabs._pages[index].is_visible_in_tree()
		and tabs._pages[tabs.selected].is_visible_in_tree() and not _dialog.visible,
		"Locked tab stays sealed and disabled and preserves the active page on real input.")


func check_refinement_layout(page: RefinementScreen) -> void:
	for size: Vector2i in [Vector2i(320, 568), Vector2i(320, 712), Vector2i(360, 800)]:
		_tree.root.size = size
		_tree.root.content_scale_size = Vector2i(320, 568)
		for locale: String in ["en", "vi"]:
			_shell._set_language(locale)
			for frame: int in 4:
				await _tree.process_frame
			var view := _shell._scroll.get_global_rect()
			var detail := page._buy.get_parent() as Control
			var bounds := page._buy.get_global_rect()
			var hint := page._note.get_parent() as OrnamentalTextSeparator
			if _shell.size.y < 590:
				_driver._check(_shell._refine_dock.visible and _shell._refine_dock.get_global_rect().encloses(bounds)
					and page.get_global_rect().encloses(bounds) and _screen.get_global_rect().encloses(bounds)
					and page._scroll.visible, "N12 short refinement purchase pinned inside body")
				if locale == "vi" and page._scroll.get_v_scroll_bar().visible:
					page._scroll.scroll_vertical = 0
					await _tree.process_frame
					var pinned_bounds := page._buy.get_global_rect()
					var before := _game.snapshot()
					await _drag_from(_screen.get_global_rect().position + Vector2(3, _screen.size.y * 0.6))
					_driver._check(page._scroll.scroll_vertical > 0 and page._buy.get_global_rect() == pinned_bounds
						and _game.snapshot() == before, "Swipe outer Tinh Luyện frame scrolls content with fixed purchase")
					page._scroll.scroll_vertical = 0
					await _tree.process_frame
			else:
				_shell._scroll.ensure_control_visible(page._buy)
				await _tree.process_frame
				_driver._check(view.encloses(page._buy.get_global_rect()), "Normal refinement purchase reachable")
			_driver._check(bounds.size.y >= 44 and detail.get_global_rect().encloses(bounds),
				"At narrow widths buy target remains 44px in its frame.")
			var state := _game.ui_snapshot("x1", "awakening")
			var id: String = page._runes[page._selected].id
			var dormant: bool = state.awakening.ranks.get(id, 0) > 0 and (state.runes[id].ascension < 1 or state.awakening.ts < page._config.rank_ts)
			_driver._check(hint.visible == dormant, "N8b dormancy hint only shown when dormant")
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
	await _driver._tap(_shell._awakening._tabs[0])
	await _driver._tap(_screen._tabs[1])
	await _driver._tap(_screen._formation._selector)
	_driver._check(_dialog.visible, "An open Formation tab can launch its chooser.")
	_game._state.rebirth_count = 12
	_game._state.awakening.ts = 1
	_game.state_changed.emit()
	await _tree.process_frame
	_check_locked(_screen._subtabs, 2)
	_driver._check(not _dialog.visible, "Lowering the authoritative cycle below the gate dismisses the stale chooser.")
	await _driver._tap(_shell._navigation.tabs[1])
	_driver._check(_shell._shop._formation.find_child("Buy_luan_chuyen", true, false).disabled, "A locked formation purchase stays disabled in the unified shop.")


func check_formation_prices() -> void:
	await _driver._tap(_shell._navigation.tabs[1])

	var price := _shell._shop.find_child("Buy_luan_chuyen", true, false) as Button
	var later := _shell._shop.find_child("Buy_ngung_hon", true, false) as Button
	var ts3 := _game.snapshot()
	_shell._shop._scroll.ensure_control_visible(price)
	await _tree.process_frame
	await _driver._tap(price)
	_driver._check(price.disabled and price.text == "6" and later.disabled and later.text == "14"
		and _game.snapshot() == ts3 and not _dialog.visible,
		"Opening the TS3 shop tab keeps each paid form gated with its own price.")
	_driver._checkpoint(5)
	_shell._shop._scroll.ensure_control_visible(price)
	await _tree.process_frame
	await _driver._capture("soul-shop-formation")
	var balance := _game._state.economy.soul_shards
	await _driver._tap(price)
	_driver._check(later.disabled and not _dialog.visible
		and _game.snapshot().awakening.purchased_forms == ["luan_chuyen"]
		and _game._state.economy.soul_shards.compare(balance.sub(BigNumber.parse("6"))) == 0,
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
	_driver._fund("1e12")
	_driver._check(not _game.preview_rebirth().ok and energy._core_texture() == RuneOrbitEnergy.CORE
		and core.accessibility_name == _shell.tr("layer.rebirth"),
		"Enough Essence alone keeps the crystal intact when another MVP2 Rebirth requirement is missing.")
	_game._state.runes.blood.ascension = 1
	_driver._open_runes()
	_driver._check(_game.preview_rebirth().ok and energy._core_texture() == RuneOrbitEnergy.CORE_READY
		and core.accessibility_name == _shell.tr("layer.rebirth"),
		"The exact eligible live quote switches to the ready icon and enables the Rebirth presentation.")
	await _driver._capture("rebirth-core-ready")
	_game._state.reduced_motion = true
	_game.state_changed.emit()
	_driver._check(not energy.is_processing() and energy._core_texture() == RuneOrbitEnergy.CORE_READY,
		"Reduced motion preserves the static ready icon through the same core draw path.")
	_game._state.reduced_motion = false
	_driver._fund("1")
	check_core_cleared()
	_driver._fund("1e12")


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
	_driver._check(rows[4].caption.text == _shell.tr("awakening.requirement.form"),
		"Fourth Rebirth shows a formation condition from its live quote.")
	await _driver._tap(_dialog._close)


func check_partial_formation() -> void:
	var page := _screen._formation
	# A locked Rune is never green, including a correctly placed one. Its
	# adjacent connector stays off until both endpoints are open and correct.
	var locked_id: String = _game._state.awakening.slots[1]
	var previously_open: bool = _game._state.runes[locked_id].unlocked
	_game._state.runes[locked_id].unlocked = false
	_game.state_changed.emit()
	_driver._check(page._slots[1].get_theme_stylebox(&"normal") == page._slots[1]._neutral and page._link_states[0] == 0
		and page._link_states[1] == 0, "Sealed formation Rune and its adjacent links stay neutral.")
	await _driver._capture("awakening-formation-partial")
	_game._state.runes[locked_id].unlocked = previously_open
	_game.state_changed.emit()
	await _drag_formation_margin()


func _drag_formation_margin() -> void:
	var original_size := _tree.root.size
	_tree.root.size = Vector2i(320, 568)
	_tree.root.content_scale_size = Vector2i(320, 568)
	await _tree.process_frame
	await _tree.process_frame
	var scroll := _shell._scroll
	scroll.scroll_vertical = 0
	await _tree.process_frame
	_driver._check(scroll.get_v_scroll_bar().visible, "Short Linh Trận viewport requires scrolling.")
	if scroll.get_v_scroll_bar().visible:
		var point := scroll.get_global_rect().position + Vector2(3, scroll.size.y * 0.72)
		await _drag_from(point)
		_driver._check(scroll.scroll_vertical > 0, "Touch-drag of the outer content margin scrolls Linh Trận.")
	_tree.root.size = original_size
	_tree.root.content_scale_size = Vector2i(320, 568)
	scroll.scroll_vertical = 0
	await _tree.process_frame


func _drag_from(point: Vector2) -> void:
	var original_touch := Input.emulate_touch_from_mouse
	var original_mouse := Input.emulate_mouse_from_touch
	Input.emulate_touch_from_mouse = true
	Input.emulate_mouse_from_touch = true
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	touch.position = point
	Input.parse_input_event(touch.xformed_by(_tree.root.get_stretch_transform()))
	Input.flush_buffered_events()
	var last := point
	for delta: float in [12.0, 32.0, 60.0, 90.0]:
		var drag := InputEventScreenDrag.new()
		drag.position = point - Vector2(0, delta)
		drag.relative = drag.position - last
		last = drag.position
		Input.parse_input_event(drag.xformed_by(_tree.root.get_stretch_transform()))
		Input.flush_buffered_events()
		await _tree.process_frame
	var release := InputEventScreenTouch.new()
	release.position = last
	Input.parse_input_event(release.xformed_by(_tree.root.get_stretch_transform()))
	Input.flush_buffered_events()
	await _tree.process_frame
	Input.emulate_touch_from_mouse = original_touch
	Input.emulate_mouse_from_touch = original_mouse
