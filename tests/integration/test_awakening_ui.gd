extends RefCounted

const MAIN := "application/run/main_scene"

var _tree: SceneTree
var _shell: MainShell
var _game: GameManagerNode
var _dialog: PresentationDialog
var _screen: AwakeningScreen
var _failures := PackedStringArray()


func run(tree: SceneTree, directory: String) -> PackedStringArray:
	_tree = tree
	tree.root.size = Vector2i(360, 800)
	tree.root.content_scale_size = tree.root.size
	TranslationServer.set_locale("vi")
	if tree.change_scene_to_file(ProjectSettings.get_setting(MAIN)) != OK:
		return ["AS-012B could not launch the configured scene."]
	await tree.scene_changed
	_game = tree.root.get_node("GameManager") as GameManagerNode
	_game.set_process(false)
	_shell = tree.current_scene.get_node("MainShell") as MainShell
	_screen = _shell._awakening
	_dialog = _shell._dialog._dialog
	if not _game.is_started() or _screen == null:
		return ["AS-012B could not start the actual UI."]
	await _rebirth(directory)
	await _resonance()
	await _formation()
	await _refinement()
	await _later_gates()
	return _failures


func _rebirth(directory: String) -> void:
	var core := _shell._runes._orbit._core
	await _tap(core)
	var requirements := _shell._dialog._requirements
	_check(_shell._dialog._mode == "requirements" and requirements._rows.size() == 2
		and requirements._progress.text.ends_with("0/2") and _dialog._confirm.disabled,
		"Fresh core opens both live requirements with a disabled reset button.")
	await _capture("rebirth-requirements")
	await _tap(_dialog._close)
	_open_runes()
	_fund("1e65")
	await _tap(core)
	var quote := _game.preview_rebirth()
	_check(_shell._dialog._mode == "rebirth" and quote.ok and not _dialog._reward_chip.visible,
		"At the exact threshold the core opens the single-wallet-row quote.")
	_game._state.economy.essence = BigNumber.parse("1e90")
	await _tap(_dialog._confirm)
	_check(_dialog._body.text == _shell.tr("awakening.stale_quote") and _game.snapshot().rebirth_count == 0,
		"A stale displayed quote cannot execute, and exposes the refreshed quote.")
	_check(_dialog._table._rows[3][2] == "2", "Updated comparison shows the new reward band.")
	_check(_game.save_game() == SaveResult.Code.SAVED, "Fresh real entry writes the staged v2 fixture.")
	var path := directory.path_join(SaveService.MAIN)
	var original := FileAccess.get_file_as_string(path)
	_check(int(JSON.parse_string(original).schema_version) == 2, "Fresh save uses schema v2.")
	var external := directory.path_join(SaveService.TEMP)
	var file := FileAccess.open(external, FileAccess.WRITE)
	file.store_string("external")
	file.close()
	var before := _game.snapshot()
	await _tap(_dialog._confirm)
	_check(_game.snapshot() == before and FileAccess.get_file_as_string(path) == original
		and _dialog._body.text == _shell.tr("status.save_failed"), "A failed UI reset rolls back state and rewards.")
	DirAccess.remove_absolute(external)
	await _tap(_dialog._confirm)
	_dialog.confirmed.emit()
	var view := _game.snapshot()
	_check(not _dialog.visible and view.awakening.ts == 1 and view.rebirth_count == 1
		and view.runes.blood.level == 1 and view.economy.soul_shards == BigNumber.parse("2").serialize(),
		"Retry resets Blood to level 1 and commits the quote once.")
	_check(FileAccess.get_file_as_string(directory.path_join(SaveService.BACKUP)) == original,
		"Successful retry rotates the original v2 save exactly once.")


func _resonance() -> void:
	await _tap(_shell._navigation.tabs[1])
	var rows := _screen._resonance._rows
	_check(rows.light_nature.get_index() == rows.blood_flame.get_index() + 1,
		"Quang–Mộc immediately follows Huyết–Viêm in the visual row order.")
	_check(rows.blood_flame.action.disabled and rows.frost_storm.action.disabled,
		"One sealed Rune and an unowned pair disable the respective actions.")
	_game._state.awakening.legacy_pairs = ["time_void", "shadow_soul"]
	_game._state.resonance_links = ["time_void", "shadow_soul"]
	_open_runes()
	_check(rows.blood_flame._status.text == _shell.tr("awakening.replace_preference"),
		"A migration with two gated preferences explains the valid replacement.")
	await _tap(rows.blood_flame.action)
	_check(_game.snapshot().resonance_links == ["time_void", "blood_flame"]
		and _game.snapshot().awakening.legacy_pairs == ["time_void", "shadow_soul"],
		"A valid link replaces the last gated preference and keeps both migrated permissions.")
	_check(rows.blood_flame._was_active and rows.frost_storm.action.disabled,
		"A default open pair activates and unpaid pairs stay gated.")
	for pair_row: ResonancePairRow in rows.values():
		_check(pair_row.size.y == 56.0, "Resonance row %s is %s px instead of 56." % [pair_row.name, pair_row.size.y])
	_game._state.runes.frost.unlocked = false
	_game.state_changed.emit()
	# The real unlock plays a 280 ms seal break. Capture after it has cleared.
	await _tree.create_timer(0.36).timeout
	for seal: SealOverlay in rows.blood_flame._seals:
		_check(seal._state == SealOverlay.State.OPEN and seal._break_progress >= 1.0,
			"Both portraits of an active pair finish clearing their seals.")
	_check(rows.frost_storm._seals[0]._state == SealOverlay.State.SEALED
		and rows.frost_storm._seals[1]._state == SealOverlay.State.OPEN,
		"Only the actually locked member keeps its seal.")
	await _capture("awakening-resonance")
	_checkpoint(2)
	_open_runes()
	await _tap(_shell._navigation.tabs[2])
	var price := _shell._shop.find_child("Buy_frost_storm", true, false) as Button
	_check(not price.disabled and price.text == "2", "Soul Hall shows the real pair price at TS2.")
	var balance := _game._state.economy.soul_shards
	await _tap(price)
	await _tap(price)
	_check(_game.snapshot().awakening.purchased_pairs == ["frost_storm"] and not _dialog.visible
		and _game._state.economy.soul_shards.compare(balance.sub(BigNumber.parse("2"))) == 0,
		"Pair permission purchase commits once and opens no dialog.")
	await _tap(_shell._navigation.tabs[1])
	await _tap(rows.frost_storm.action)
	_check(rows.frost_storm._was_active, "Owned pair can activate only after its two Runes open.")


func _formation() -> void:
	await _tap(_screen._tabs[1])
	var page := _screen._formation
	await _tap(page._selector)
	var selector := _shell._dialog._selector
	_check(selector._rows.size() == 3 and selector._rows.tu_linh.button.disabled
		and selector._rows.ngung_hon.button.disabled, "Selector shows locked forms before their cycle gates.")
	await _tap(_dialog._close)
	_checkpoint(5)
	await _tap(_shell._navigation.tabs[2])
	await _tap(_shell._shop.find_child("Buy_luan_chuyen", true, false) as Button)
	await _tap(_shell._navigation.tabs[1])
	await _tap(page._selector)
	await _capture("awakening-formation-selector")
	_check(not selector._rows.luan_chuyen.button.disabled and selector._rows.ngung_hon.button.disabled,
		"Selector exposes purchased forms and keeps gated forms disabled.")
	await _tap(selector._rows.luan_chuyen.button)
	_check(not _dialog.visible and _game.snapshot().awakening.selected == "luan_chuyen",
		"Selecting the actual purchased form saves its stable ID.")
	var first: String = _game.snapshot().awakening.slots[0]
	var second: String = _game.snapshot().awakening.slots[1]
	await _tap(page._slots[0])
	await _tap(page._slots[1])
	var swapped: Array = _game.snapshot().awakening.slots
	_check(swapped[0] == second and swapped[1] == first, "Two touches swap exactly two slots.")
	var target: Array = _game._catalog.awakening.forms.luan_chuyen.slots
	_check(page._slots.size() == 10 and page._slots.all(func(slot: AwakeningRuneSlot) -> bool:
		return slot._icon.size.x >= 46.0 and slot.size.x >= 48.0 and slot.size.y >= 63.0),
		"The 2×5 formation retains its touch targets and larger portraits at 360px.")
	for index: int in target.size():
		var slot := page._slots[index]
		var expected := slot._matched if swapped[index] == target[index] else slot._neutral
		_check(slot.get_theme_stylebox(&"normal") == expected, "Formation uses the border for the actual slot match.")
	await _tap(page._slots[0])
	_check(page._slots[0].get_theme_stylebox(&"normal") == page._slots[0]._selected,
		"A selected formation slot uses its own frame.")
	await _capture("awakening-formation")
	await _tap(page._slots[0])
	for index: int in target.size():
		var other: int = _game.snapshot().awakening.slots.find(target[index])
		if index != other:
			await _tap(page._slots[index])
			await _tap(page._slots[other])
	_check(_game.ui_snapshot("x1", "awakening").formation_active and page._status.text.begins_with("10/10"),
		"Only the exact ten slots activate the chosen form.")


func _refinement() -> void:
	await _tap(_screen._tabs[2])
	var page := _screen._refinement
	_check(page._buy.disabled, "Refinement purchase is gated until TS6.")
	_checkpoint(6)
	_check(page._buy.disabled, "Refinement also needs that Rune to Ascend.")
	_game._state.runes.blood.ascension = 1
	_game.state_changed.emit()
	_check(not page._buy.disabled and page._quote.price == 1, "Rank 1 has the real price and Ascension gate.")
	await _tap(page._buy)
	await _tap(page._buy)
	_check(_game.snapshot().awakening.ranks == {"blood": 1} and page._buy.disabled,
		"A repeat cannot buy the next rank at the previous Ascension.")
	_game._state.runes.blood.ascension = 0
	_game.state_changed.emit()
	_check(page._note.text == _shell.tr("awakening.refinement_dormant"),
		"An owned dormant rank has its own Ascension note.")
	_check(page._slots[0].get_theme_stylebox(&"normal") == page._slots[0]._selected
		and page._slots[1].get_theme_stylebox(&"normal") == page._slots[1]._neutral,
		"Refinement uses the shared selected and neutral tile frames.")
	await _capture("awakening-refinement")


func _later_gates() -> void:
	await _tap(_shell._navigation.tabs[0])
	_checkpoint(2)
	await _tap(_shell._runes._orbit._core)
	var rows := _shell._dialog._requirements._rows
	_check(rows[2].caption.text.contains("2") and rows[3].amounts.text == "1 / 2",
		"Third Rebirth shows its subset Ascension and default-pair conditions.")
	await _tap(_dialog._close)
	_checkpoint(3)
	await _tap(_shell._runes._orbit._core)
	_check(rows[3].caption.text == _shell.tr("awakening.requirement.form"),
		"Fourth Rebirth shows a formation condition from its live quote.")
	await _tap(_dialog._close)


func _checkpoint(ts: int) -> void:
	_game._state.rebirth_count = ts
	_game._state.awakening.ts = ts
	_game._state.economy.soul_shards = BigNumber.parse("40")
	_game.state_changed.emit()


func _open_runes() -> void:
	for rune: RuneState in _game._state.runes.values():
		rune.unlocked = true
	_game.state_changed.emit()


func _fund(amount: String) -> void:
	_game._state.economy.essence = BigNumber.parse(amount)
	_game.state_changed.emit()


func _tap(button: Button) -> void:
	for scroll: ScrollContainer in [_shell._scroll, _shell._shop._scroll]:
		if scroll.is_ancestor_of(button):
			scroll.ensure_control_visible(button)
	await _tree.process_frame
	await _tree.process_frame
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = button.get_global_rect().get_center()
		_tree.root.push_input(event, true)
	await _tree.process_frame


func _capture(name: String) -> void:
	for flag: String in OS.get_cmdline_user_args():
		if flag.begins_with("--capture-awakening-dir="):
			await RenderingServer.frame_post_draw
			var file := flag.trim_prefix("--capture-awakening-dir=").path_join(name + ".png")
			_check(_tree.root.get_texture().get_image().save_png(file) == OK, "Could not save " + name)


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)
