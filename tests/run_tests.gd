extends SceneTree

const BALANCE_RULES_TEST = preload("res://tests/integration/test_balance_rules.gd")
const PHANTOM_TEST = preload("res://tests/integration/test_phantom.gd")
const DARK_HALL_TEST = preload("res://tests/integration/test_dark_hall.gd")
const CORE_V2_TEST = preload("res://tests/integration/test_core_v2.gd")
const PURIFICATION_TEST = preload("res://tests/integration/test_purification.gd")
const BREAKTHROUGH_TEST = preload("res://tests/integration/test_breakthrough.gd")
const TRANSCENDENCE_UI_TEST = preload("res://tests/integration/test_transcendence_ui.gd")
const TRANSCENDENCE_TEST = preload("res://tests/integration/test_transcendence.gd")
const AWAKENING_UI_TEST = preload("res://tests/integration/test_awakening_ui.gd")
const AWAKENING_TEST = preload("res://tests/integration/test_awakening.gd")
const AWAKENING_SAVE_TEST = preload("res://tests/integration/test_awakening_save.gd")
const V16_TEST = preload("res://tests/integration/test_v16_presentation.gd")
const RESONANCE_TEST = preload("res://tests/integration/test_resonance.gd")
const BOUNDARY_TEST = preload("res://tests/unit/test_progression_boundaries.gd")
const PROGRESSION_TEST = preload("res://tests/integration/test_progression.gd")
const OFFLINE_TEST = preload("res://tests/integration/test_offline.gd")
const SAVE_CODEC_TEST = preload("res://tests/unit/test_save_codec.gd")
const SAVE_SERVICE_TEST = preload("res://tests/integration/test_save_service.gd")
const PLAYTEST_SAVE_TEST = preload("res://tests/integration/test_playtest_save.gd")
const STARTUP_TEST = preload("res://tests/integration/test_startup.gd")
const IDLE_UI_TEST = preload("res://tests/integration/test_idle_presentation.gd")
const BIG_NUMBER_TEST = preload("res://tests/unit/test_big_number.gd")
const CONFIG_TEST = preload("res://tests/integration/test_config.gd")
const RUNTIME_TEST = preload("res://tests/integration/test_game_runtime.gd")
const PRICING_TEST = preload("res://tests/unit/test_rune_upgrade_pricing.gd")
const PURCHASE_TEST = preload("res://tests/integration/test_rune_purchases.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var directory := "user://test_saves_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if DirAccess.make_dir_absolute(directory) != OK:
		push_error("Could not isolate test saves.")
		quit(1)
		return
	GameBootstrap.save_directory = directory
	var flags := OS.get_cmdline_user_args()
	var failures := PackedStringArray()
	if "--core-v2" in flags:
		failures = CORE_V2_TEST.new().run()
		failures.append_array(OFFLINE_TEST.new().run(directory))
		failures.append_array(SAVE_SERVICE_TEST.new().run(directory))
	elif "--balance-rules" in flags:
		failures = BALANCE_RULES_TEST.new().run()
	elif "--phantom" in flags:
		failures = PHANTOM_TEST.new().run(directory)
	elif "--dark-hall" in flags:
		failures = DARK_HALL_TEST.new().run(directory)
	elif "--purification" in flags:
		failures = PURIFICATION_TEST.new().run(directory)
		failures.append_array(CONFIG_TEST.new().run())
	elif "--breakthrough" in flags:
		failures = BREAKTHROUGH_TEST.new().run(directory)
		failures.append_array(BIG_NUMBER_TEST.new().run())
	elif "--transcendence" in flags:
		failures = TRANSCENDENCE_TEST.new().run(directory)
	elif "--awakening-ui" in flags or "--transcendence-ui" in flags:
		if "--transcendence-ui" in flags:
			failures = await TRANSCENDENCE_UI_TEST.new().run(self, directory)
		else:
			failures = await AWAKENING_UI_TEST.new().run(self, directory)
		for name: String in [SaveService.MAIN, SaveService.BACKUP, SaveService.TEMP]:
			var path := directory.path_join(name)
			if FileAccess.file_exists(path):
				DirAccess.remove_absolute(path)
	elif "--v16-presentation" in flags or "--playtest-save" in flags:
		if "--v16-presentation" in flags:
			failures = await V16_TEST.new().run(self, directory)
		else:
			failures = await PLAYTEST_SAVE_TEST.new().run(self, directory)
		for name: String in [SaveService.MAIN, SaveService.BACKUP, SaveService.TEMP]:
			var path := directory.path_join(name)
			if FileAccess.file_exists(path):
				DirAccess.remove_absolute(path)
	elif "--awakening" in flags:
		failures = AWAKENING_TEST.new().run()
		failures.append_array(AWAKENING_SAVE_TEST.new().run(directory))
		failures.append_array(CONFIG_TEST.new().run())
		failures.append_array(SAVE_CODEC_TEST.new().run())
		failures.append_array(RESONANCE_TEST.new().run(directory))
	elif "--ui-only" in flags:
		failures = await IDLE_UI_TEST.new().run(self)
		failures.append_array(await STARTUP_TEST.new().run(self))
		for name: String in [SaveService.MAIN, SaveService.BACKUP]:
			var path := directory.path_join(name)
			if FileAccess.file_exists(path):
				DirAccess.remove_absolute(path)
	else:
		failures = PROGRESSION_TEST.new().run(directory)
		failures.append_array(BOUNDARY_TEST.new().run())
		failures.append_array(RESONANCE_TEST.new().run(directory))
		if not "--progression" in flags:
			failures.append_array(CORE_V2_TEST.new().run())
			failures.append_array(BREAKTHROUGH_TEST.new().run(directory))
			failures.append_array(PURIFICATION_TEST.new().run(directory))
			failures.append_array(DARK_HALL_TEST.new().run(directory))
			failures.append_array(BALANCE_RULES_TEST.new().run())
			failures.append_array(PHANTOM_TEST.new().run(directory))
			failures.append_array(TRANSCENDENCE_TEST.new().run(directory))
			failures.append_array(AWAKENING_TEST.new().run())
			failures.append_array(AWAKENING_SAVE_TEST.new().run(directory))
			failures.append_array(await _run_regressions(directory))
	var preferences_path := directory.path_join(PresentationPreferences.FILE_NAME)
	if FileAccess.file_exists(preferences_path):
		if DirAccess.remove_absolute(preferences_path) != OK:
			failures.append("Could not remove temporary presentation preferences.")
	if DirAccess.remove_absolute(directory) != OK:
		failures.append("Could not remove the temporary save directory.")
	for failure: String in failures:
		push_error(failure)
	print("Godot test runner: %d failure(s)." % failures.size())
	quit(0 if failures.is_empty() else 1)


func _run_regressions(directory: String) -> PackedStringArray:
	var failures: PackedStringArray = await STARTUP_TEST.new().run(self)
	failures.append_array(await IDLE_UI_TEST.new().run(self))
	failures.append_array(BIG_NUMBER_TEST.new().run())
	failures.append_array(CONFIG_TEST.new().run())
	failures.append_array(RUNTIME_TEST.new().run())
	failures.append_array(PRICING_TEST.new().run())
	failures.append_array(PURCHASE_TEST.new().run())
	failures.append_array(SAVE_CODEC_TEST.new().run())
	failures.append_array(SAVE_SERVICE_TEST.new().run(directory))
	failures.append_array(OFFLINE_TEST.new().run(directory))
	return failures
