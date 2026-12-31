extends RefCounted


static func verify(driver: RefCounted, tree: SceneTree, game: GameManagerNode,
		dialog: PresentationDialog, row: int) -> void:
	await tree.process_frame
	await tree.process_frame
	driver._check(not dialog._scroll.get_v_scroll_bar().visible, "Reset copy fits in the reference portrait.")
	var button_rect := dialog._confirm.get_global_rect()
	var center := button_rect.get_center()
	var panel_rect := dialog._panel.get_global_rect()
	var session := dialog.get_parent() as SessionDialogs
	var cell: Label = session._requirements._rows[0].amounts if row == 0 else dialog._table._cells[row + 1][1]
	var before := cell.text
	var cell_rect := cell.get_global_rect()
	var save_directory := GameBootstrap.save_directory
	driver._check(game.save_game() == SaveResult.Code.SAVED, "Persist the starting reset fixture.")
	var previous_save := FileAccess.get_file_as_bytes(save_directory.path_join(SaveService.MAIN))
	var previous_emulation := Input.emulate_mouse_from_touch
	Input.emulate_mouse_from_touch = true
	var press := InputEventScreenTouch.new()
	press.position = center
	press.pressed = true
	driver._input_touch(press)
	var step := game._catalog.game.tick_seconds
	game._state.runes.blood.phase = 0.999
	game._process(step)
	await tree.process_frame
	await tree.process_frame
	driver._check((cell.text != before if row == 0 else cell.text == before),
		"Production updates Essence but leaves derived Ascension Power unchanged during a touch.")
	driver._check(dialog._confirm.get_global_rect() == button_rect and dialog._panel.get_global_rect() == panel_rect
		and cell.get_global_rect() == cell_rect,
		"Live production must preserve confirmation bounds while touch is held. Button %s → %s, panel %s → %s, cell %s → %s." % [
			button_rect, dialog._confirm.get_global_rect(), panel_rect, dialog._panel.get_global_rect(),
			cell_rect, cell.get_global_rect()])
	var reward: Dictionary = game.preview_rebirth().reward.serialize() if row == 0 else {}
	var mastery := game.snapshot().runes.blood.mastery as Dictionary
	var release := InputEventScreenTouch.new()
	release.position = center
	driver._input_touch(release)
	await tree.process_frame
	Input.emulate_mouse_from_touch = previous_emulation
	if not reward.is_empty():
		driver._check(BigNumber.deserialize(game.snapshot().economy.soul_shards).compare(BigNumber.deserialize(reward)) == 0, "Rebirth uses the reward at touch release.")
	var backup := FileAccess.get_file_as_bytes(save_directory.path_join(SaveService.BACKUP))
	driver._check(not previous_save.is_empty() and backup == previous_save, "Reset rotates the save exactly once.")
	var saved := game._saves.load_game()
	driver._check(saved.state != null and saved.state.snapshot() == game._state.snapshot(),
		"The confirmation is persisted before the result is presented.")
	driver._check(game.snapshot().runes.blood.mastery == mastery, "The commit retains Mastery from the live tick.")
