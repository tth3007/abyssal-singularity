extends SceneTree

const SESSION := preload("res://scripts/core/qa/qa_session.gd")
const ISOLATION := preload("res://tests/integration/test_qa_session.gd")
const SAVES := preload("res://tests/integration/test_save_service.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var failures := PackedStringArray()
	var args := OS.get_cmdline_user_args()
	var directory := "user://gm_checks_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if DirAccess.make_dir_absolute(directory) != OK:
		quit(1)
		return
	var active := "qa" if GameBootstrap.qa_enabled() else "real"
	if GameBootstrap.save_directory != "user://core_v2/" + active:
		failures.append("Wrong default save namespace")
	GameBootstrap.save_directory = directory.path_join("core_v2/" + active)
	if not GameBootstrap.qa_enabled():
		var manager := GameManagerNode.new()
		GameBootstrap.start(manager)
		var session := SESSION.new(manager)
		if SaveService.safe_directory(SaveService.QA) or session.command("scenario", "ts3-formation") == "" \
				or session.command("offline", "300") == "" or session.command("speed", "10") == "":
			failures.append("Non-QA allowed session or CLI fixture")
		manager.free()
		change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
		await scene_changed
		if current_scene.find_child("GmEntry", true, false) != null or DirAccess.dir_exists_absolute(directory.path_join("core_v2/qa")):
			failures.append("Unexpected non-QA entry")
		print("GM disabled. Scenario flag ignored, no test directory or shortcut.")
		if "--qa-gm" in args:
			failures.append("Editor QA flag unavailable")
	elif "--gm-ui" in args:
		failures.append_array(await preload("res://tests/integration/test_qa_ui.gd").new().run(self))
	elif "--qa-scenario" in args:
		var index := args.find("--qa-scenario") + 1
		var id := args[index] if index < args.size() else ""
		var manager := GameManagerNode.new()
		GameBootstrap.start(manager)
		if SESSION.new(manager).command("scenario", id) != "":
			failures.append("Expected one of " + str(SESSION.FIXTURES.SCENARIOS.keys()))
		else:
			print("GM ", id, " TS=", manager.snapshot().awakening.ts, " active=", manager.ui_snapshot("x1", "runes").active)
		manager.free()
	else:
		failures.append_array(SAVES.new().run(directory))
		failures.append_array(ISOLATION.new().run(directory))
		var recovery := preload("res://tests/integration/test_save_notifications.gd").new()
		failures.append_array(await recovery.run(self, directory))
	for failure: String in failures:
		push_error(failure)
	print("GM checks: %d failure(s)." % failures.size())
	quit(0 if failures.is_empty() else 1)
