extends RefCounted

const HOTFIX_LAYOUT = preload("res://tests/integration/test_rune_hotfix_layout.gd")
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
	await _purchases()
	await _reset_and_shop()
	await _offline()
	_failures.append_array(await RESONANCE_UI_TEST.new().run(self, _tree, _shell, _game))
	return _failures


func _purchases() -> void:
	var runes := _shell._runes
	var card := runes._card
	_check(runes._orbit._buttons.size() == 10 and runes.entries.all(
		func(entry: Dictionary) -> bool: return entry.icon != null
	), "All ten orbit buttons must use the approved textures.")
	await _drag_content()
	for index: int in runes.entries.size():
		await _click(runes._orbit._buttons[index])
		var id: String = runes.entries[index].id
		_check(card.entry.id == id, "Orbit tap did not select %s." % id)
		if id != "blood":
			_check(card._action.disabled and card._status.text.contains(
				UiParts.localized_number(_game.ui_snapshot("x1", "runes").rune_actions[id].cost)),
				"Locked %s must show its actual unlock requirement." % id)
	await _capture("runes-locked")
	await _click(_shell._navigation.tabs[2])
	_check(_shell._navigation.tabs[2].disabled and not _shell._shop.is_visible_in_tree()
		and _shell._navigation.tabs[2].accessibility_description == _shell.tr("shop.locked"),
		"Locked Soul Shop must explain its gate and keep Runes visible.")
	_shell._section = "soul_shop"
	_shell._refresh()
	_check(_shell._section == "runes" and runes.visible, "Stale Soul Shop selection must fall back to Runes.")
	_shell._section = "resonance"
	_shell._refresh()
	_check(_shell._section == "runes", "Stale Resonance selection must fall back to Runes.")
	await _click(_shell._navigation.tabs[0])
	await _click(runes._orbit._buttons[0])
	await _click(runes._orbit_toggle)
	_check(not runes._orbit.visible and runes._orbit_toggle.text == "+"
		and not runes._orbit._energy.is_processing(), "Collapse must keep the detail and stop particles.")
	_game._process(10.0)
	await _click(card._action)
	_check(_game.snapshot().runes.blood.level == 2, "Buy x1 must buy the first Blood level.")
	_fund("1e9")
	await _click(runes._modes[1])
	await _click(card._action)
	_check(_game.snapshot().runes.blood.level == 12, "Buy x10 must buy ten levels.")
	await _click(runes._modes[2])
	await _click(card._action)
	_check(_game.snapshot().runes.blood.level == 100, "Buy x100 must stop at the cap.")
	await _capture("runes-maxed-ascend")
	await _ascension(card)
	_fund("1e12")
	await _click(runes._modes[3])
	await _click(card._action)
	_check(_game.snapshot().runes.blood.level == 125, "MAX must buy to the next affordable cap.")
	await _unlock_and_check_cycles()


func _ascension(card: RuneCard) -> void:
	var modal := _shell._dialog
	var before := _game.snapshot()
	await _click(card._action)
	_check(modal._mode == "ascension", "A maxed Rune should open Ascension confirmation.")
	_check_dialog()
	await _capture("ascension")
	_tree.root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await _tree.process_frame
	_check(not modal.is_open() and _game.snapshot() == before, "Android Back must dismiss without Ascending.")
	await _click(card._action)
	await _click(modal._dialog._cancel)
	_check(not modal.is_open() and _game.snapshot() == before, "Cancel must leave the capped Rune as it was.")
	await _click(card._action)
	await _click(modal._dialog._confirm)
	_check(_game.snapshot().runes.blood.ascension == 1 and not modal.is_open(),
		"Confirm must commit Ascension exactly once.")


func _unlock_and_check_cycles() -> void:
	var runes := _shell._runes
	await _click(runes._orbit_toggle)
	_fund("1e100")
	for index: int in runes.entries.size():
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
		_check(runes._card._cycle_bar.visible and runes._card._cycle_bar.remaining.text.contains("s"),
			"%s must show its phase and remaining seconds." % id)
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
	await _click(_shell._navigation.tabs[3])
	_check(not energy.is_processing(), "A hidden Rune screen stops the orbit.")
	await _click(_shell._settings._motion)
	await _click(_shell._navigation.tabs[0])
	_check(not energy.is_processing(), "Reduced motion keeps the orbit static.")
	await _capture("runes-reduced-motion")
	await _click(_shell._navigation.tabs[3])
	await _click(_shell._settings._motion)
	await _click(_shell._navigation.tabs[0])
	var selected: RuneState = _game._state.runes[runes._card.entry.id]
	var original_power := selected.power
	var original_mastery := selected.mastery
	selected.power = BigNumber.parse("1.234e1000")
	selected.mastery = BigNumber.parse("9.876e900")
	_fund("1e1000")
	var card := runes._card
	_check(card._power.text.contains("e1000") and card._mastery._total.text.contains("e900"),
		"The selected card must read massive Power and Mastery values.")
	var quote: Dictionary = _game.ui_snapshot("max", "runes").rune_actions[card.entry.id]
	var displayed := _shell.tr("rune.buy_format") % [quote.count, UiParts.localized_number(quote.cost)]
	_check(card._action.text == displayed, "The sole buy button must show the live quote count and cost.")
	_failures.append_array(await HOTFIX_LAYOUT.new().run(_tree, _shell, "ten-unlocked"))
	selected.power = original_power
	selected.mastery = original_mastery
	_game.state_changed.emit()


func _check_cycle_projection() -> void:
	var predictions := _game.ui_snapshot("x1", "runes").cycle_seconds as Dictionary
	var states := _game.snapshot().runes as Dictionary
	var step := _game._catalog.game.tick_seconds
	for id: String in states:
		var elapsed: float = predictions[id]
		var state: RuneState = _game._state.runes[id]
		var production := _game._runtime.production(id)
		var advance := production.speed(state.level, _game._runtime.soul_bonuses().speed) * step
		var mastery := state.mastery
		var ticks := roundi((elapsed + _game._runtime.simulation_remainder()) / step)
		for tick: int in ticks:
			state = production.after_tick(state, advance)
			if tick + 1 < ticks:
				_check(state.mastery.compare(mastery) == 0, "%s estimate skipped an earlier cycle." % id)
		_check(state.mastery.compare(mastery) > 0, "%s estimate ended before a cycle completed." % id)


func _reset_and_shop() -> void:
	await _click(_shell._navigation.tabs[3])
	_shell._settings._options.item_selected.emit(1)
	_check(_shell._title.text == "Vực Thẳm Vô Tận", "Settings must apply Vietnamese.")
	TranslationServer.set_locale("fr")
	_check(TranslationServer.translate("game.title") == "Abyssal Singularity", "Unknown locales fall back to English.")
	_shell._settings._options.item_selected.emit(1)
	await _click(_shell._navigation.tabs[0])
	_fund("1e11")
	var runes := _shell._runes
	_check(not runes._card._rebirth.visible and not _game.preview_rebirth().ok, "Ineligible Rebirth must not offer an action.")
	_fund("1e1000")
	var dialog := _shell._dialog._dialog
	await _click(runes._card._rebirth)
	_check(not dialog._confirm.disabled and _shell._header._essence.text == "1e1000", "Show eligible Rebirth and long values.")
	_check_dialog()
	await _capture("rebirth")
	var large_preview := dialog._body.text
	_fund("1e16")
	_check(dialog._body.text != large_preview, "The reward text must follow the current live quote.")
	var before := _game.snapshot()
	await _click(dialog._cancel)
	_check(_game.snapshot() == before and not _shell._dialog.is_open(), "Rebirth Cancel must preserve all progress.")
	await _click(runes._card._rebirth)
	var quoted := _game.preview_rebirth().reward.serialize()
	await _click(dialog._confirm)
	_check(_shell._dialog._mode == "reward" and _shell._dialog._gain == quoted,
		"The report must show the committed reward.")
	dialog.confirmed.emit()
	_check(_game.snapshot().rebirth_count == 1, "A duplicate confirmation must be ignored.")
	await _click(dialog._cancel)
	await _click(_shell._navigation.tabs[2])
	_check(_shell._shop._upgrades.visible and _shell._shop._rows.size() == 4, "First Rebirth opens four Soul upgrades.")
	await _click(_shell._shop._rows.multiplier.action)
	_check(_game.snapshot().soul_upgrades.get("multiplier") == 1, "Soul Shop must commit a permanent upgrade.")


func _offline() -> void:
	var clock := _game._clock
	clock.checkpoint = clock.now() - 120
	_game._begin_offline()
	_shell._refresh()
	_check(_game.is_catching_up() and _shell._shop._rows.multiplier.action.disabled, "Catch-up must disable game actions.")
	while _game.is_catching_up():
		_game._process(0.0)
	_check(_shell._dialog._mode == "offline", "Committed catch-up must open its report.")
	await _tree.process_frame
	await _tree.process_frame
	_check_dialog()
	var committed: Dictionary = _game.snapshot().economy.essence
	await _capture("offline")
	await _click(_shell._dialog._dialog._cancel)
	_check(not _shell._dialog.is_open() and committed == _game.snapshot().economy.essence,
		"Offline acknowledgement must leave the already-applied balance intact.")


func _check_dialog() -> void:
	var dialog := _shell._dialog._dialog
	var panel := dialog._panel.get_global_rect()
	_check(dialog.is_visible_in_tree() and _shell.get_global_rect().encloses(panel)
		and dialog._scroll.size.y > 0.0 and panel.encloses(dialog._cancel.get_global_rect()),
		"%s dialog geometry: panel %s, scroll %s, dismiss %s." % [
			_shell._dialog._mode, panel, dialog._scroll.size, dialog._cancel.get_global_rect(),
		])


func _drag_content() -> void:
	var scroll := _shell._scroll
	var runes := _shell._runes
	scroll.scroll_vertical = 0
	await _tree.process_frame
	var point := runes._orbit._buttons[1].get_global_rect().get_center()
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
	_check(not scroll.visible and scroll.scroll_vertical == 0, "Dragging must not scroll the Rune page.")
	_check(runes._card.entry.id == "blood", "A drag must not select the Rune where it started.")
	scroll.scroll_vertical = 0


func _input_touch(event: InputEvent) -> void:
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _fund(value: String) -> void:
	_game._state.economy.essence = BigNumber.parse(value)
	_game.state_changed.emit()


func _click(button: Button) -> void:
	if _shell._scroll.is_ancestor_of(button):
		_shell._scroll.ensure_control_visible(button)
	await _tree.process_frame
	await _tree.process_frame
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = button.get_global_rect().get_center()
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
