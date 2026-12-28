extends RefCounted

var _failures := PackedStringArray()
var _shell: MainShell
var _game: GameManagerNode
var _tree: SceneTree


func run(tree: SceneTree, game: GameManagerNode) -> PackedStringArray:
	_tree = tree
	_game = game
	_shell = tree.current_scene.get_node("MainShell") as MainShell
	_game.set_process(false)
	await _purchases()
	await _reset_and_shop()
	await _offline()
	return _failures


func _purchases() -> void:
	var runes := _shell._runes
	var blood := runes.get_node("blood") as RuneCard
	var flame := runes.get_node("flame") as RuneCard
	_check(runes._cards.size() == 10 and runes.entries.all(
		func(entry: Dictionary) -> bool: return entry.icon != null
	), "All ten Rune cards must resolve their approved icons.")
	_check(flame._action.disabled, "Fresh Flame must show an unavailable unlock.")
	await _click(_shell._nav[1])
	_check(_shell._shop._gate.visible and not _shell._shop._upgrades.visible, "Fresh Soul Shop must explain its gate.")
	await _click(_shell._nav[0])
	_game._process(10.0)
	runes._orbit.hide()
	await _click(blood._action)
	_check(_game.snapshot().runes.blood.level == 2, "Clicking Buy x1 must purchase the first Blood level.")
	_fund("1e9")
	await _click(runes._modes[1])
	await _click(blood._action)
	_check(_game.snapshot().runes.blood.level == 12, "Clicking Buy x10 must purchase ten levels.")
	await _click(runes._modes[2])
	await _click(blood._action)
	_check(_game.snapshot().runes.blood.level == 100, "Buy x100 must stop at the Rune cap.")
	await _click(blood._action)
	_check(_shell._dialog._mode == "ascension", "A maxed Rune should open its Ascension preview.")
	await _capture("ascension")
	await _click(_shell._dialog._dialog._confirm)
	_check(_game.snapshot().runes.blood.ascension == 1, "Confirm must commit Ascension exactly once.")
	_fund("1e12")
	await _click(runes._modes[3])
	await _click(blood._action)
	_check(_game.snapshot().runes.blood.level == 125, "MAX must buy to the new affordable cap.")
	_fund("1e9")
	await _click(flame._action)
	_check(_game.snapshot().runes.flame.unlocked, "The Rune card must unlock Flame through GameManager.")


func _reset_and_shop() -> void:
	await _click(_shell._nav[2])
	_shell._settings._options.item_selected.emit(1)
	_check(_shell._title.text == "Vực Thẳm Vô Tận", "The Settings signal must apply the Vietnamese game title.")
	TranslationServer.set_locale("fr")
	_check(TranslationServer.translate("game.title") == "Abyssal Singularity", "Unknown locales must fall back to English.")
	_shell._settings._options.item_selected.emit(1)
	await _click(_shell._nav[0])
	_fund("1e11")
	await _click(_shell._runes._rebirth)
	var dialog := _shell._dialog._dialog
	_check(dialog._confirm.disabled, "Rebirth below the threshold must disable confirmation.")
	_fund("1e1000")
	_check(not dialog._confirm.disabled and _shell._header._essence.text == "1e1000",
		"An open preview and large resource values must update from state_changed.")
	await _capture("rebirth")
	var large_preview := dialog._body.text
	_fund("1e16")
	_check(dialog._body.text != large_preview, "The reward text must follow the current live quote.")
	var quoted := _game.preview_rebirth().reward.serialize()
	await _click(dialog._confirm)
	_check(_shell._dialog._mode == "reward" and _shell._dialog._gain == quoted,
		"The reward dialog must show the committed Rebirth signal value.")
	var rebirth_count: int = _game.snapshot().rebirth_count
	dialog.confirmed.emit()
	_check(_game.snapshot().rebirth_count == rebirth_count and rebirth_count == 1, "A duplicate confirmation must be ignored.")
	await _click(dialog._cancel)
	await _click(_shell._nav[1])
	_check(_shell._shop._upgrades.visible and _shell._shop._rows.size() == 4, "The first Rebirth opens four Soul upgrades.")
	await _capture("soul-shop")
	await _click(_shell._shop._rows.multiplier.action)
	_check(_game.snapshot().soul_upgrades.get("multiplier") == 1, "The Soul Shop card must commit a permanent upgrade.")


func _offline() -> void:
	var clock := _game._clock
	clock.checkpoint = clock.now() - 120
	_game._begin_offline()
	_shell._refresh()
	_check(_game.is_catching_up() and _shell._shop._rows.multiplier.action.disabled, "Catch-up must disable game actions.")
	while _game.is_catching_up():
		_game._process(0.0)
	_check(_shell._dialog._mode == "offline", "Committed catch-up must open the offline report.")
	var committed: Dictionary = _game.snapshot().economy.essence
	await _capture("offline")
	await _click(_shell._dialog._dialog._cancel)
	_check(not _shell._dialog.is_open() and committed == _game.snapshot().economy.essence,
		"Offline acknowledgement must leave the already-applied balance intact.")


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
