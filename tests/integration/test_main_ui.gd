extends RefCounted

const OVERVIEW_UI = preload("res://tests/integration/test_rune_overview_ui.gd")
const LIVE_RESET_TOUCH = preload("res://tests/integration/test_live_reset_touch.gd")
const OFFLINE_UI = preload("res://tests/integration/test_offline_ui.gd")
const HEADER_UI = preload("res://tests/integration/test_header_ui.gd")
const HOTFIX_LAYOUT = preload("res://tests/integration/test_rune_hotfix_layout.gd")
const SOUL_SHOP_UI_TEST = preload("res://tests/integration/test_soul_shop_ui.gd")
const RESONANCE_UI_TEST = preload("res://tests/integration/test_resonance_ui.gd")

var _failures := PackedStringArray()
var _shell: MainShell
var _game: GameManagerNode
var _tree: SceneTree


func run(tree: SceneTree, game: GameManagerNode) -> PackedStringArray:
	_tree = tree
	_game = game
	_shell = tree.current_scene.get_node("MainShell") as MainShell
	_game.set_process(false)
	_failures.append_array(await HOTFIX_LAYOUT.new().run(tree, _shell, "one-unlocked"))
	await _languages()
	await HEADER_UI.new().run(self, _tree, _shell, _game)
	await OVERVIEW_UI.new().run(self, tree, _shell, game)
	await _unlock_and_check_cycles()
	await _reset_and_shop()
	await OFFLINE_UI.new().run(self, _tree, _shell, _game)
	_failures.append_array(await RESONANCE_UI_TEST.new().run(self, _tree, _shell, _game))
	return _failures


func _languages() -> void:
	await _click(_shell._navigation.tabs[0])
	await _click(_shell._runes._orbit._settings)
	var settings := _shell._settings
	var initial: Dictionary = _game.snapshot()
	_check(PresentationPreferences.supported_locale("en-US") == "en"
		and PresentationPreferences.supported_locale("vi-VN") == "vi",
		"Settings accepts commonly formatted regional locale codes.")
	_check(settings._options.get_item_metadata(settings._options.selected) == "vi",
		"Vietnamese regional startup must select Tiếng Việt.")
	for locale: String in ["en", "vi"]:
		for index: int in settings._options.item_count:
			if settings._options.get_item_metadata(index) == locale:
				settings._options.item_selected.emit(index)
				break
		_check(settings._options.get_item_metadata(settings._options.selected) == locale
			and TranslationServer.get_locale() == locale and _game.snapshot() == initial,
			"Language selection must persist the code and leave gameplay unchanged.")
		await _check_settings_controls(locale)
	_check(settings.get_theme_stylebox(&"panel") is StyleBoxTexture, "Settings uses the shared void frame.")
	_check(settings._version.text == str(ProjectSettings.get_setting("application/config/version")), "Settings displays the real version.")
	await _capture("settings-vietnamese")
	_check(settings._close.custom_minimum_size.y == 44
		and absf(settings._close.get_global_rect().get_center().x - settings.get_global_rect().get_center().x) < 1.0,
		"Settings Close is compact and centered below the content.")
	await _click(settings._close)
	_check(_shell._section == "runes", "Settings Close returns to the Rune page.")


func _check_settings_controls(locale: String) -> void:
	var settings := _shell._settings
	var original_size := _tree.root.size
	for portrait: Vector2i in HOTFIX_LAYOUT.PORTRAITS:
		_tree.root.size = portrait
		_tree.root.content_scale_size = Vector2i(320, 568)
		await _tree.process_frame
		await _tree.process_frame
		var group := settings._title.get_parent() as Control
		_check(absf(group.get_global_rect().get_center().x - settings.get_global_rect().get_center().x) <= 0.5
			and settings._close.custom_minimum_size.y == 44 and absf(settings._close.get_global_rect().get_center().x - settings.get_global_rect().get_center().x) <= 0.5,
			"Settings title group and independent Close fit at %s (%s)." % [portrait, locale])
		var rect := _shell._scroll.get_global_rect().grow(0.5)
		for control: Control in [settings._options, settings._motion_on, settings._motion_off]:
			_check(control.size.y == 44 and rect.encloses(control.get_global_rect()),
				"Settings touch controls fit at %s (%s)." % [portrait, locale])
	_tree.root.size = original_size
	_tree.root.content_scale_size = Vector2i(320, 568)
	await _tree.process_frame


func _unlock_and_check_cycles() -> void:
	var runes := _shell._runes
	_fund("1e100")
	for index: int in runes.entries.size():
		if _shell._dialog._mode == "rune_detail":
			await _click(_shell._dialog._dialog._close)
		var id: String = runes.entries[index].id
		await _click(runes._orbit._buttons[index])
		_check(runes._modes[3].button_pressed, "Global MAX must persist across Rune selections.")
		if id != "blood":
			_check(runes._orbit._buttons[index].accessibility_name.contains(_shell.tr("status.unlock_ready")),
				"Ready Rune must announce its state.")
			_check(not runes._card._action.disabled and not _game.snapshot().runes[id].unlocked,
				"%s must be available before purchase." % id)
			if index == 1:
				await _capture("runes-unlock-ready")
			await _click(runes._card._action)
		_check(_game.snapshot().runes[id].unlocked, "%s must unlock via the selected action." % id)
		_check(runes._card._cycle_bar.visible and runes._card._cycle_bar.remaining.text.ends_with(" giây" if TranslationServer.get_locale() == "vi" else " s"),
			"%s must show its phase and remaining seconds." % id)
	await _click(_shell._dialog._dialog._close)
	_game._process(0.5)
	_check_cycle_projection()
	await _check_energy_and_large_values()


func _check_energy_and_large_values() -> void:
	var runes := _shell._runes
	var energy := runes._orbit._energy
	_check(energy.is_processing() and energy._producing.count(1) == 10, "Ten producing runes animate.")
	energy.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	_check(not energy.is_processing(), "Application pause stops the orbit.")
	energy.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	_check(energy.is_processing(), "Application resume restarts the visible orbit.")
	await _click(_shell._navigation.tabs[0])
	await _click(_shell._runes._orbit._settings)
	_check(not energy.is_processing(), "A hidden Rune screen stops the orbit.")
	await _click(_shell._settings._motion_off)
	await _click(_shell._navigation.tabs[0])
	_check(not energy.is_processing(), "Reduced motion keeps the orbit static.")
	await _capture("runes-reduced-motion")
	await _click(_shell._navigation.tabs[0])
	await _click(_shell._runes._orbit._settings)
	await _click(_shell._settings._motion_on)
	await _click(_shell._navigation.tabs[0])
	var selected: RuneState = _game._state.runes[runes._card.entry.id]
	var original_rank := selected.ascension
	var original_mastery := selected.mastery
	selected.ascension = 50
	selected.mastery = BigNumber.parse("9.876e900")
	_fund("1e1000")
	var card := runes._card
	_check(card._power.text.contains("e" + _game.snapshot().runes[card.entry.id].power.e) and not card.find_children("*", "Control", true, false).any(
		func(node: Node) -> bool: return node is MasteryDetail and node.is_visible_in_tree()
	)
		and selected.mastery.compare(BigNumber.parse("9.876e900")) == 0,
		"The card shows large Power while hidden Mastery remains available to the runtime.")
	var quote: Dictionary = _game.ui_snapshot("max", "runes").rune_actions[card.entry.id]
	var displayed := _shell.tr("rune.buy_format") % [quote.count, UiParts.localized_number(quote.cost)]
	_check(card._action.text == displayed, "Buy must show the live quote count and cost.")
	_failures.append_array(await HOTFIX_LAYOUT.new().run(_tree, _shell, "ten-unlocked"))
	selected.ascension = original_rank
	selected.mastery = original_mastery
	_game.state_changed.emit()


func _check_cycle_projection() -> void:
	var view := _game.ui_snapshot("x1", "runes")
	var predictions := view.cycle_timing as Dictionary
	var sum := BigNumber.parse("0")
	for rate: Dictionary in view.rune_income.values():
		sum = sum.add(BigNumber.deserialize(rate))
	var ratio := sum.div(BigNumber.deserialize(view.stats.income))
	_check(ratio != null and absf(float(ratio.serialize().m) * pow(10.0, float(ratio.serialize().e)) - 1.0) < 0.000001, "Rune rate shares equal aggregate Essence per second.")
	var states := _game.snapshot().runes as Dictionary
	var step := _game._catalog.game.tick_seconds
	for id: String in states:
		var elapsed: float = predictions[id].remaining
		var state: RuneState = _game._state.runes[id]
		var production := _game._runtime.production(id)
		var advance := production.speed(state.level, _game._runtime.soul_bonuses().speed, state.ascension) * step
		var mastery := state.mastery
		var ticks := roundi((elapsed + _game._runtime.simulation_remainder()) / step)
		for tick: int in ticks:
			state = production.after_tick(state, advance)
			if tick + 1 < ticks:
				_check(state.mastery.compare(mastery) == 0, "%s estimate skipped an earlier cycle." % id)
		_check(state.mastery.compare(mastery) > 0, "%s estimate ended before a cycle completed." % id)


func _reset_and_shop() -> void:
	await _click(_shell._navigation.tabs[0])
	await _click(_shell._runes._orbit._settings)
	_shell._settings._options.item_selected.emit(1)
	_check(_shell._settings._version_label.text == "Phiên bản" and not _shell._stack.has_node("Title"), "Settings must apply Vietnamese.")
	TranslationServer.set_locale("fr")
	_check(TranslationServer.translate("game.title") == "Abyssal Singularity", "Unknown locales fall back to English.")
	_shell._settings._options.item_selected.emit(1)
	await _click(_shell._navigation.tabs[0])
	_fund("1e10")
	var runes := _shell._runes
	_check(runes._orbit._core.visible and not runes._orbit._core.disabled
		and not _game.preview_rebirth().ok and _shell._header._secondary[1].text.is_empty(),
		"Ineligible Rebirth keeps the core tappable and leaves the reward line empty.")
	await _capture("runes-rebirth-not-ready")
	_game._state.economy.essence = BigNumber.deserialize(_game.preview_rebirth().requirements[0].required)
	_game.state_changed.emit()
	_check(runes._orbit._core.visible and _game.preview_rebirth().ok, "Rebirth is offered at the exact threshold.")
	_fund("1e1000")
	await _capture("runes-rebirth-ready")
	await _click(_shell._header.wallets[1])
	_check(_shell._stat_popover._wallet_rows.values[1].text == UiParts.wallet_number(_game.preview_rebirth().reward.serialize()),
		"Eligible Soul Stones info shows the actual quote.")
	await _capture("wallet-soul-rebirth-eligible")
	await _click(_shell._stat_popover._close)
	var dialog := _shell._dialog._dialog
	var before_preview := _game.snapshot()
	await _click(runes._orbit._core)
	_check(_game.snapshot() == before_preview and not dialog._body.text.contains(_shell.tr("stat.mastery")),
		"Core opens a preview without granting reward or naming Mastery.")
	_check(not dialog._confirm.disabled and _shell._header._amounts[0].text == "1e1000", "Show eligible Rebirth and long values.")
	var requirements := _shell._dialog._requirements
	_check(requirements._rows[0].amounts.text.begins_with("1e1000 / ")
		and requirements._rows[0].status.text == "✓", "Display live Essence against the threshold.")
	_check_dialog()
	_check(requirements._reset_summary.reset_title.visible and requirements._reset_summary.keep_title.visible, "Rebirth has a shared two-line summary.")
	await _check_reset_portraits("rebirth", ResetPreview.REBIRTH_ICON, "layer.rebirth")
	await _capture("rebirth")
	_fund("1e12")
	_check(not dialog._offline_rewards.visible, "The live preview has no duplicate reward chip.")
	var before := _game.snapshot()
	await _click(dialog._cancel)
	_check(_game.snapshot() == before and not _shell._dialog.is_open(), "Rebirth Cancel must preserve all progress.")
	await _click(runes._orbit._core)
	_check(requirements._reward.text == "+%s %s" % [UiParts.localized_number(_game.preview_rebirth().reward.serialize()),
		_shell.tr("currency.soul_shards")], "The modal shows the exact reward once.")
	_tree.root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_check(not _shell._dialog.is_open() and _game.snapshot() == before, "Back dismisses Rebirth and preserves progress.")
	var locked_rects := SOUL_SHOP_UI_TEST.footer_rects(_shell)
	await _click(runes._orbit._core)
	# Just below the next displayed digit, so that one tick is visible.
	_fund("1.0049999e12")
	_game.state_changed.emit()
	await LIVE_RESET_TOUCH.verify(self, _tree, _game, dialog, 0)
	_check(not _shell._dialog.is_open() and not runes._orbit._energy._rebirth_ready
		and runes._orbit._buttons[1]._seal._state != SealOverlay.State.OPEN, "Rebirth restores seals and normal core with no follow-up popup.")
	dialog.confirmed.emit()
	_check(_game.snapshot().rebirth_count == 1, "A duplicate confirmation must be ignored.")
	SOUL_SHOP_UI_TEST.check_unlocked_tabs(self, _shell, locked_rects)
	await _click(_shell._navigation.tabs[1])
	var multiplier := _shell._shop._rows.multiplier
	_check(not multiplier.action.disabled, "Rebirth balance enables the initial Soul Hall purchase.")
	await _click(multiplier.action)
	_check(_game.snapshot().soul_upgrades.get("multiplier") == 1 and multiplier._price.text == "2", "One purchase updates the level and price.")
	_failures.append_array(await SOUL_SHOP_UI_TEST.new().run(self, _tree, _shell, _game))


func _check_reset_portraits(mode: String, icon: Texture2D, title_key: String, rune_name: String = "") -> void:
	var dialog := _shell._dialog._dialog
	var original := _tree.root.size
	var language := TranslationServer.get_locale()
	for locale: String in ["vi", "en"]:
		_shell._set_language(locale)
		for portrait: Vector2i in [Vector2i(320, 568), Vector2i(360, 800), Vector2i(412, 915)]:
			_tree.root.size = portrait
			_tree.root.content_scale_size = Vector2i(320, 568)
			await _tree.process_frame
			await _tree.process_frame
			await _tree.process_frame
			var expected := _shell.tr(title_key)
			if not rune_name.is_empty():
				expected = expected % UiParts.rune_name(_shell._runes._card.entry)
			_check_dialog()
			_check(dialog._heading.text == expected and dialog._icon.texture == icon
				and UiParts.text_width(dialog._heading, dialog._heading.get_theme_font_size(&"font_size")) <= dialog._heading.size.x
				and (mode == "rebirth" and portrait.y < 800 or not dialog._scroll.get_v_scroll_bar().visible)
				and dialog._panel.get_global_rect().encloses(dialog._confirm.get_global_rect()),
				"%s title, icon and action fit in %s at %s. Title: %s, width: %s, scrollbar: %s." % [mode, locale, portrait, dialog._heading.text, dialog._heading.size.x, dialog._scroll.get_v_scroll_bar().visible])
	_tree.root.size = original
	_tree.root.content_scale_size = Vector2i(320, 568)
	_shell._set_language(language)
	await _tree.process_frame
	await _tree.process_frame


func _check_dialog() -> void:
	var dialog := _shell._dialog._dialog
	var panel := dialog._panel.get_global_rect()
	_check(dialog.is_visible_in_tree() and _shell.get_global_rect().encloses(panel)
		and panel.size.y <= (640.0 if _shell._dialog._mode == "rebirth" else 440.0) and dialog._scroll.size.y > 0.0
		and panel.encloses((dialog._claim if _shell._dialog._mode == "offline" else dialog._close).get_global_rect()),
		"%s dialog geometry: panel %s, scroll %s, dismiss %s." % [
			_shell._dialog._mode, panel, dialog._scroll.size, dialog._cancel.get_global_rect(),
		])


func _drag_content() -> void:
	var scroll := _shell._scroll
	var runes := _shell._runes
	scroll.scroll_vertical = 0
	await _tree.process_frame
	await _swipe_from(runes._orbit._buttons[1].get_global_rect().get_center())
	_check(not scroll.visible and scroll.scroll_vertical == 0, "Dragging must not scroll the fixed outer Rune page.")
	_check(runes._list_scroll.scroll_vertical > 0, "Dragging outside the list scrolls the Rune overview.")
	_check(runes._card.entry.id == "blood" and not _shell._dialog.is_open(), "A drag must not select the Rune where it started.")
	runes._list_scroll.scroll_vertical = 0
	await _tree.process_frame
	await _tree.process_frame
	var level: int = _game.snapshot().runes.blood.level
	await _swipe_from(runes._rows[0].action.get_global_rect().get_center())
	_check(runes._list_scroll.scroll_vertical > 0 and _game.snapshot().runes.blood.level == level
		and not _shell._dialog.is_open(), "Dragging across the purchase target scrolls without buying.")
	runes._list_scroll.scroll_vertical = 0
	scroll.scroll_vertical = 0


func _swipe_from(point: Vector2) -> void:
	var emulated_touch := Input.emulate_touch_from_mouse
	var emulated_mouse := Input.emulate_mouse_from_touch
	# Supply a touchscreen hint on desktop. Input then forwards both the
	# finger events and the mouse events used by Godot 4.7's ScrollContainer.
	Input.emulate_touch_from_mouse = true
	Input.emulate_mouse_from_touch = true
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	touch.position = point
	_input_touch(touch)
	var previous := point
	for offset: float in [12.0, 36.0, 60.0, 84.0]:
		var drag := InputEventScreenDrag.new()
		drag.position = point - Vector2(0, offset)
		drag.relative = drag.position - previous
		previous = drag.position
		_input_touch(drag)
		await _tree.process_frame
	var release := InputEventScreenTouch.new()
	release.position = previous
	_input_touch(release)
	await _tree.process_frame
	Input.emulate_touch_from_mouse = emulated_touch
	Input.emulate_mouse_from_touch = emulated_mouse


func _input_touch(event: InputEvent) -> void:
	Input.parse_input_event(event.xformed_by(_tree.root.get_stretch_transform()))
	Input.flush_buffered_events()


func _fund(value: String) -> void:
	_game._state.economy.essence = BigNumber.parse(value)
	_game.state_changed.emit()


func _click(button: Button) -> void:
	for scroll: ScrollContainer in [_shell._shop._scroll, _shell._runes._list_scroll, _shell._scroll]:
		if scroll.is_ancestor_of(button):
			scroll.ensure_control_visible(button)
	await _tree.process_frame
	await _tree.process_frame
	await _click_at(button.get_global_rect().get_center())


func _click_at(position: Vector2) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = position
		_tree.root.push_input(event, true)
	await _tree.process_frame


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _capture(name: String) -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--capture-dir="):
			await RenderingServer.frame_post_draw
			var file := argument.trim_prefix("--capture-dir=").path_join(name + ".png")
			_check(_tree.root.get_texture().get_image().save_png(file) == OK, "Could not save " + file)
