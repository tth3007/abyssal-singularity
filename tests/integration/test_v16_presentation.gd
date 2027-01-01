extends RefCounted

var _failures := PackedStringArray()
var _game: GameManagerNode
var _shell: MainShell
var _bar: RuneCycleBar
var _wall_time := 1000


func run(tree: SceneTree, directory: String) -> PackedStringArray:
	TranslationServer.set_locale("vi")
	if tree.change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene")) != OK:
		return ["Could not open the configured main scene."]
	await tree.scene_changed
	_game = tree.root.get_node("GameManager") as GameManagerNode
	if not _game.is_started():
		return ["Main scene did not start GameManager."]
	_game.set_process(false)
	_wall_time = _game._clock.checkpoint
	_game._clock._utc_now = func() -> int: return _wall_time
	_shell = tree.current_scene.get_node("MainShell") as MainShell
	_bar = _shell._runes._card._cycle_bar
	await _settings(tree)
	_shell._runes._orbit._buttons[0].pressed.emit()
	_slow_cycle()
	await _pause_and_offline(tree, directory)
	_selection_and_speed()
	_fractional_wrap()
	return _failures


func _settings(tree: SceneTree) -> void:
	var before := _game.snapshot()
	_shell._runes._orbit._settings.pressed.emit()
	_check(not _bar.is_processing(), "Settings must stop selected Rune frame updates.")
	var settings := _shell._settings
	for locale: String in ["en", "vi"]:
		settings._options.item_selected.emit(0 if locale == "en" else 1)
		for size: Vector2i in [Vector2i(320, 568), Vector2i(360, 800), Vector2i(412, 915)]:
			tree.root.size = size
			tree.root.content_scale_size = Vector2i(320, 568)
			for frame: int in 4:
				await tree.process_frame
			_check_settings_layout(settings, size, locale)
	_check(_game.snapshot() == before and TranslationServer.get_locale() == "vi",
		"Changing language must preserve gameplay and apply Vietnamese.")
	_shell._navigation.tabs[0].pressed.emit()


func _check_settings_layout(settings: LanguageSettings, size: Vector2i, locale: String) -> void:
	var motion := settings._motion_on.get_parent() as Control
	var language := settings._options.get_global_rect()
	var version := (settings._version.get_parent() as Control).get_global_rect()
	var content := settings._language.get_parent().get_parent() as Control
	var layout := content.get_global_rect().grow(0.5)
	var context := "Settings %s at %s" % [locale, size]
	_check(settings.is_visible_in_tree() and not _shell._scroll.get_v_scroll_bar().visible
		and absf(language.get_center().x - motion.get_global_rect().get_center().x) < 0.5
		and absf(language.get_center().x - version.get_center().x) < 0.5,
		"%s: value centers %s, %s, %s; vertical scrollbar %s." % [
			context, language.get_center().x, motion.get_global_rect().get_center().x,
			version.get_center().x, _shell._scroll.get_v_scroll_bar().visible,
		])
	for label: Label in [settings._language, settings._motion_label, settings._version_label]:
		var row := label.get_parent() as HBoxContainer
		var icon := row.get_child(0) as TextureRect
		_check(icon != null and icon.texture != null and row.size.y == 56.0
			and label.get_line_count() <= 2 and layout.encloses(label.get_global_rect())
			and label.get_global_rect().end.x < language.position.x,
			context + ": row label and its icon fit without overlapping the value.")
	for button: Button in [settings._options, settings._motion_on, settings._motion_off]:
		_check(button.size.y == 44.0 and layout.encloses(button.get_global_rect()),
			context + ": settings touch target fits.")
	_check(layout.encloses(settings._motion_help.get_global_rect())
		and settings._motion_help.get_global_rect().position.y >= motion.get_global_rect().end.y
		and settings._version.text == str(ProjectSettings.get_setting("application/config/version"))
		and not settings._version.get_parent() is BaseButton,
		context + ": help and real read-only version fit.")
	print("V16 Settings %s at %dx%d." % [locale, size.x, size.y])


func _slow_cycle() -> void:
	var initial := _game.snapshot()
	var reference_state := _game._state.simulation_copy()
	var reference := GameBootstrap.create_runtime(_game._catalog, reference_state)
	var previous_fraction := 0.0
	var previous_tenths := 100
	var changes := 0
	for frame: int in range(1, 641):
		_advance_frame(1.0 / 64.0)
		var tenths := _bar._shown_tenths
		if frame < 640:
			_check(tenths == 100 - floori(frame * 10.0 / 64.0) and tenths in [previous_tenths, previous_tenths - 1],
				"Slow Blood timer drifted at frame %d." % frame)
			_check(_bar.bar.value > previous_fraction and _bar.bar.value < 1.0,
				"Slow Blood fill stalled, regressed or completed early at frame %d." % frame)
			changes += int(tenths != previous_tenths)
		previous_fraction = _bar.bar.value
		previous_tenths = tenths
		if frame == 1:
			_check(_game.snapshot() == initial and is_equal_approx(_bar.bar.value, 1.0 / 640.0),
				"First frame projects fill without changing the committed state.")
	_check(changes == 99 and _bar.bar.value == 0.0 and _bar.remaining.text == "10,0 giây",
		"One full Blood cycle shows each tenth and resets on exactly its committed wrap.")
	_check(reference.advance(10.0) == 40 and reference.snapshot() == _game.snapshot()
		and _game._state.runes.blood.mastery.compare(BigNumber.parse("1")) == 0
		and BigNumber.deserialize(_game.snapshot().runes.blood.power).compare(BigNumber.parse("1")) == 0,
		"640 UI frames equal 40 authoritative ticks, one mastery credit and constant Power.")
	print("V16 Blood cycle: 640 frames and %d tenth transitions checked." % changes)


func _pause_and_offline(tree: SceneTree, directory: String) -> void:
	_advance_frame(0.125)
	var before := _game.snapshot()
	var fraction := _bar.bar.value
	tree.root.propagate_notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	var on_disk := _game._saves.load_game()
	if on_disk.state == null:
		_failures.append("Paused save could not be loaded: " + SaveResult.Code.keys()[on_disk.code])
		tree.root.propagate_notification(Node.NOTIFICATION_APPLICATION_RESUMED)
		return
	_advance_frame(0.5)
	_check(not _bar.is_processing() and _bar.bar.value == fraction and before == _game.snapshot()
		and before == on_disk.state.snapshot() and is_equal_approx(on_disk.remainder, 0.125),
		"Pause freezes presentation and saves committed phase plus the untouched remainder.")
	_wall_time += 11
	tree.root.propagate_notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	await tree.process_frame
	_check(_game.is_catching_up() and not _bar.is_processing(), "Offline loading suspends frame updates.")
	var reports: Array[int] = []
	_game.offline_completed.connect(func(seconds: int, _gain: Dictionary) -> void: reports.append(seconds))
	var reference := GameBootstrap.create_runtime(_game._catalog, on_disk.state, on_disk.remainder)
	reference.advance(11.0)
	while _game.is_catching_up():
		_game._process(0.0)
	var committed := _game.snapshot()
	_check(reports == [11] and preload("res://tests/integration/offline_comparison.gd").same_progress(reference.snapshot(), committed.duplicate(true)) and not _bar.is_processing()
		and is_equal_approx(_bar.bar.value, 0.1125) and _bar.remaining.text == "8,9 giây",
		"Offline commits once and suspends the hidden detail until reopened.")
	_shell._dialog._dialog._claim.pressed.emit()
	_shell._dialog._dialog._claim.pressed.emit()
	var fresh := GameManagerNode.new()
	GameBootstrap.start_from_storage(fresh, _game._catalog, directory, _game._clock._utc_now)
	_check(not fresh.is_catching_up() and fresh.snapshot() == committed and _game.snapshot() == committed
		and is_equal_approx(fresh._runtime.simulation_remainder(), 0.125),
		"Duplicate Claim and reloading at the same clock time grant no duplicate production.")
	fresh.free()
	_shell._runes._orbit._buttons[0].pressed.emit()
	print("V16 pause, offline parity, save round-trip and duplicate Claim checked.")


func _selection_and_speed() -> void:
	var runes := _shell._runes
	var state := _game._state
	state.economy.essence = BigNumber.parse("1e14")
	runes._orbit._buttons[1].pressed.emit()
	_check(not _bar.is_processing() and not _bar.visible, "Locked selection stops updates.")
	_check(_game.buy_rune("flame").ok and _bar.is_processing() and _bar.bar.value > 0.0,
		"Unlocking the selected Rune uses its own timing and the current remainder.")
	runes._orbit._buttons[0].pressed.emit()
	_check(is_equal_approx(_bar.bar.value, 0.1125), "Switching back restores Blood's live phase.")
	_check(_game.buy_levels("blood", "x1").ok and _bar._period < 10.0
		and _bar.bar.value > 0.1125, "Buying a level reprojects with effective speed.")
	_check(_game.buy_levels("blood", "max").ok and _game.ascend("blood").ok
		and is_equal_approx(_bar.bar.value, 0.03725) and _bar.remaining.text == "3,4 giây",
		"Ascension resets the phase and immediately displays the new period.")
	for rune: RuneState in _game._state.runes.values():
		rune.unlocked = true
	_game._state.economy.essence = BigNumber.parse("1e65")
	_check(_game.rebirth(_game.preview_rebirth()).ok and is_equal_approx(_bar.bar.value, 0.0125),
		"Rebirth displays the restored Blood phase and live remainder.")
	# Fixture reaches the display threshold without a broad progression simulation.
	_game._state.soul_upgrades["speed"] = 45
	_game.state_changed.emit()
	_advance_frame(0.05)
	_check(is_equal_approx(_bar._period, 1.0) and _bar.bar.value == 1.0
		and _bar.remaining.text == "0,9 giây", "At one second the fill stays full with a live countdown.")
	_game._state.soul_upgrades["speed"] = 50
	_game.state_changed.emit()
	_advance_frame(0.025)
	_check(_bar._period < 1.0 and _bar.bar.value == 1.0,
		"Below one second the fill also stays full.")
	_game._state.soul_upgrades.erase("speed")
	_check(_game.set_reduced_motion(true).ok, "Effects preference commits through GameManager.")
	_advance_frame(0.12)
	var committed_phase: float = _game.snapshot().runes.blood.phase
	_advance_frame(0.11)
	_check(_bar.bar.value == committed_phase and _bar.remaining.text == "9,6 giây",
		"Reduced-motion fill stays on committed phase while the countdown remains readable.")
	print("V16 selection, speed, Ascension, Rebirth, full-fill threshold and reduced motion checked.")


func _fractional_wrap() -> void:
	_check(_game.set_reduced_motion(false).ok, "Re-enable smooth fill before testing fractional wraps.")
	var blood := _game._state.runes["blood"]
	blood.phase = 0.99
	var starting_mastery := blood.mastery
	_game.state_changed.emit()
	_advance_frame(0.2499 - _game._runtime.simulation_remainder())
	_check(_bar.bar.value > 0.99 and _bar.bar.value < 1.0 and _bar.remaining.text == "0,1 giây"
		and blood == _game._state.runes["blood"],
		"A fractional final step cannot fill, wrap or pay before the next commit.")
	_advance_frame(0.0002)
	_check(_bar.bar.value < 0.02 and _game._state.runes["blood"].mastery.compare(
		starting_mastery.add(BigNumber.parse("1"))) == 0,
		"The committed fractional wrap snaps the fill and credits exactly one cycle.")
	print("V16 fractional final step checked.")


func _advance_frame(seconds: float) -> void:
	_game._process(seconds)
	if _bar.is_processing():
		_bar._process(seconds)


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)
