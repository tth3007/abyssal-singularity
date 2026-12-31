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
	GameBootstrap.save_directory = directory
	if not GameBootstrap.qa_enabled():
		var session := SESSION.new()
		var manager := GameManagerNode.new()
		GameBootstrap.start(manager)
		if session.enter(manager) or session.command("scenario", "ts3-formation") == "":
			failures.append("Non-QA allowed session or CLI fixture")
		session.free()
		manager.free()
		change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
		await scene_changed
		if current_scene.find_child("GmEntry", true, false) != null or DirAccess.dir_exists_absolute(directory.path_join(SESSION.FOLDER)):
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
		var session := SESSION.new()
		if not session.enter(manager) or session.command("scenario", id) != "":
			failures.append("Expected one of " + str(SESSION.FIXTURES.SCENARIOS.keys()))
		else:
			print("GM ", id, " TS=", session.snapshot().awakening.ts, " active=", session.ui_snapshot("x1", "runes").active)
		session.free()
		manager.free()
	else:
		failures.append_array(SAVES.new().run(directory))
		failures.append_array(ISOLATION.new().run(directory))
	for failure: String in failures:
		push_error(failure)
	print("GM checks: %d failure(s)." % failures.size())
	quit(0 if failures.is_empty() else 1)
