extends RefCounted

const SAVED_ESSENCE := "3.751e10"
const SAVED_PHASE := 0.4375
var _saved_bytes: PackedByteArray

var _failures := PackedStringArray()
var _now := 0
var _tree: SceneTree
var _manager: GameManagerNode
var _shell: MainShell


func run(tree: SceneTree, directory: String) -> PackedStringArray:
	_tree = tree
	_now = int(Time.get_unix_time_from_system())
	var catalog := ConfigService.new().load_catalog("res://data", true)
	var save_path := directory.path_join(SaveService.MAIN)
	if not _seed_fixture(catalog, save_path):
		return ["Could not create the isolated Core V2 playtest save."]
	_tree.root.size = Vector2i(360, 800)
	_tree.root.content_scale_size = Vector2i(320, 568)
	TranslationServer.set_locale("vi")
	if _tree.change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene")) != OK:
		return ["Could not cold-start the main scene with the playtest save."]
	await _tree.scene_changed
	_manager = _tree.root.get_node("GameManager") as GameManagerNode
	_shell = _tree.current_scene.get_node("MainShell") as MainShell
	if not _manager.is_started():
		return ["The valid Core V2 save failed to start."]
	_manager.set_process(false)
	_now = _manager._clock.now()
	_manager._clock._utc_now = func() -> int: return _now
	await _startup_report()
	await _resume_and_ascend()
	await _capture("playtest-ascended-360x800-vi")
	await _autosave_recovery(directory)
	return _failures


func _autosave_recovery(directory: String) -> void:
	var notice := _shell._notice_popup
	var locks_at_success: Array[bool] = []
	var failures: Array[int] = []
	_manager.save_succeeded.connect(func() -> void: locks_at_success.append(_manager._mutating))
	_manager.save_failed.connect(func(code: SaveResult.Code) -> void: failures.append(code))
	# Block the temporary slot in the isolated fixture without changing committed bytes.
	var temp := directory.path_join(SaveService.TEMP)
	if DirAccess.make_dir_absolute(temp) != OK:
		_failures.append("Could not block the temporary save slot.")
		return
	_manager.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	_check(DirAccess.remove_absolute(temp) == OK, "Could not restore the temporary save slot.")
	_check(failures == [SaveResult.Code.STORAGE_CHANGED] and locks_at_success.is_empty(),
		"A failed pause save must report failure only.")
	_check(_manager.save_game() == SaveResult.Code.UNAVAILABLE and locks_at_success.is_empty(),
		"A save while paused must not report success.")
	_manager.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	notice.dismiss_transient()
	_check(notice.is_visible_in_tree() and notice.key == "status.save_failed",
		"The save warning must persist until a verified save.")
	await _capture_notice("failed")
	_manager._process(_manager._catalog.game.autosave_seconds)
	_check(locks_at_success == [false] and notice.key.is_empty() and not notice.visible,
		"Autosave must signal once after unlocking and clear the save warning.")
	await _capture_notice("recovered")
	_check_restart(_manager.snapshot(), "Restart must restore the progress committed by autosave.")
	_check_other_notices(notice, locks_at_success)


func _check_restart(expected: Dictionary, message: String) -> void:
	var restored := GameManagerNode.new()
	var code := GameBootstrap.start_from_storage(restored, _manager._catalog,
		GameBootstrap.save_directory, func() -> int: return _now)
	_check(code == SaveResult.Code.LOADED and restored.snapshot() == expected and not restored.is_catching_up(), message)
	restored.free()


func _check_other_notices(notice: ShellNotice, locks_at_success: Array[bool]) -> void:
	notice.show_key("status.locked")
	_check(_manager.save_game() == SaveResult.Code.SAVED and locks_at_success == [false, false]
		and notice.visible and notice.key == "status.locked" and not notice._timer.is_stopped(),
		"Direct save must signal once without dismissing a timed notice.")
	notice.show_key("status.start_failed", true)
	_manager._process(_manager._catalog.game.autosave_seconds)
	_check(locks_at_success == [false, false, false] and notice.visible and notice.key == "status.start_failed",
		"Autosave must preserve unrelated persistent notices.")


func _capture_notice(state: String) -> void:
	_tree.root.size = Vector2i(720, 1600)
	for locale: String in ["vi", "en"]:
		_shell._set_language(locale)
		await _settle()
		await _capture("playtest-save-%s-720x1600-%s" % [state, locale])


func _seed_fixture(catalog: ConfigCatalog, path: String) -> bool:
	if catalog == null:
		return false
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	var state := GameBootstrap.create_state(catalog)
	state.runes.blood.level = 100
	state.runes.blood.phase = SAVED_PHASE
	state.economy.essence = BigNumber.parse(SAVED_ESSENCE)
	var codec := SaveCodec.new(catalog, GameBootstrap.create_pricing(catalog))
	state.rebirth_count = 7
	state.awakening.ts = 7
	state.awakening.purchased_pairs = ["time_void"]
	state.resonance_links = ["time_void"]
	_saved_bytes = codec.encode(state, _now - 120, 0.0).to_utf8_buffer()
	var written := file.store_buffer(_saved_bytes)
	file.close()
	return written


func _startup_report() -> void:
	var loaded := _manager.snapshot()
	_check(loaded.runes.blood.level == 100 and loaded.runes.blood.ascension == 0,
		"Cold start must preserve the original Blood progression.")
	_check(loaded.runes.blood.power == BigNumber.parse("1.085").pow(99).serialize()
		and loaded.economy.essence == BigNumber.parse(SAVED_ESSENCE).serialize()
		and loaded.runes.blood.phase == SAVED_PHASE,
		"Cold start must preserve phase, Power and Essence earned with the original balance.")
	_check(loaded.rebirth_count == 7 and loaded.awakening.ts == 7
		and loaded.awakening.purchased_pairs == ["time_void"] and loaded.resonance_links == ["time_void"],
		"Actual startup preserves lifetime, the configured permission and preference; cycle TS is restored.")
	_check(not _shell._navigation.tabs[1].disabled and _shell._navigation.tabs[2].disabled,
		"TS7 opens Soul Hall and Awakening.")
	_check(_manager.is_catching_up(), "Old save must trigger startup catch-up.")
	_finish_catch_up()
	await _settle()
	_check(_shell._dialog._mode == "offline", "Old save must show its offline report before any resize.")
	_check_dialog()
	await _capture("playtest-offline-360x800-vi")
	var after := _manager.snapshot()
	var backup := GameBootstrap.save_directory.path_join(SaveService.BACKUP)
	_check(FileAccess.get_file_as_bytes(backup) == _saved_bytes, "First v2 commit keeps the byte-identical V2 backup.")
	var checkpoint := _manager._clock.checkpoint
	var dialog := _shell._dialog._dialog
	_check(dialog._claim.has_focus() and not dialog._close.is_visible_in_tree(),
		"The startup report focuses Claim and hides Close.")
	await _tap(dialog._claim)
	_check(not _shell._dialog.is_open() and not dialog.visible and _manager.snapshot() == after,
		"Touch dismissal clears the startup overlay and preserves credited progress.")
	await _capture("playtest-offline-dismissed-360x800-vi")
	_now = checkpoint
	_check_restart(after, "Restart at the committed timestamp must reload the same progress without a duplicate offline grant.")


func _resume_and_ascend() -> void:
	var dialog := _shell._dialog._dialog
	var action := _shell._runes._rows[0].action
	_now = _manager._clock.checkpoint
	await _click(action)
	_check(_shell._dialog._mode == "ascension", "Saved cap must show its real Ascension action.")
	_check_dialog()
	await _capture("playtest-ascension-360x800-vi")
	_manager.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	_now += 5
	_manager.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	_finish_catch_up()
	await _settle()
	_check(_shell._dialog._mode == "offline", "Resume must replace the stale confirmation with the committed report.")
	_check_dialog()
	var report_state := _manager.snapshot()
	_check(not dialog._claim.has_focus(), "A report replacing a touch-opened preview keeps pointer focus clear.")
	await _press_enter()
	_check(not dialog.visible and action.has_focus() and _manager.snapshot() == report_state,
		"Keyboard dismissal restores the prior action and preserves the credited state.")
	_check(_manager.snapshot().runes.blood.level == 100, "Closing the report must not reset Blood.")
	await _click(action)
	await _click(dialog._cancel)
	_check(_manager.snapshot().runes.blood.level == 100, "Cancel must leave the saved cap intact.")
	await _click(action)
	await _click(dialog._confirm)
	_check(_manager.snapshot().runes.blood.ascension == 1 and _manager.snapshot().runes.blood.level == 1,
		"Confirm must Ascend the restored Rune once.")


func _finish_catch_up() -> void:
	var deadline := Time.get_ticks_msec() + 5000
	while _manager.is_catching_up() and Time.get_ticks_msec() < deadline:
		_manager._process(0.0)
	_check(not _manager.is_catching_up(), "Catch-up timed out.")


func _check_dialog() -> void:
	var dialog := _shell._dialog._dialog
	var bounds := dialog._panel.get_global_rect()
	_check(dialog.is_visible_in_tree() and _shell.get_global_rect().encloses(bounds)
		and bounds.size.y <= 440.0 and dialog._scroll.size.y > 0.0
		and bounds.encloses((dialog._claim if _shell._dialog._mode == "offline" else dialog._close).get_global_rect()),
		"Cold startup and resume dialogs must fit and show a dismiss action.")


func _click(button: Button) -> void:
	if _shell._scroll.is_ancestor_of(button):
		_shell._scroll.ensure_control_visible(button)
	await _settle()
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = button.get_global_rect().get_center()
		_tree.root.push_input(event, true)
	await _settle()


func _tap(button: Button) -> void:
	var previous := Input.emulate_mouse_from_touch
	Input.emulate_mouse_from_touch = true
	for pressed: bool in [true, false]:
		var event := InputEventScreenTouch.new()
		event.pressed = pressed
		event.position = button.get_global_rect().get_center()
		Input.parse_input_event(event.xformed_by(_tree.root.get_stretch_transform()))
		Input.flush_buffered_events()
	await _settle()
	Input.emulate_mouse_from_touch = previous


func _press_enter() -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_ENTER
		event.pressed = pressed
		_tree.root.push_input(event, true)
	await _settle()


func _settle() -> void:
	await _tree.process_frame
	await _tree.process_frame


func _capture(name: String) -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--capture-dir="):
			await RenderingServer.frame_post_draw
			var file := argument.trim_prefix("--capture-dir=").path_join(name + ".png")
			_check(_tree.root.get_texture().get_image().save_png(file) == OK, "Could not save " + file)


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)
