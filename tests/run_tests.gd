extends SceneTree

const STARTUP_TEST = preload("res://tests/integration/test_startup.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var failures: PackedStringArray = await STARTUP_TEST.new().run(self)
	for failure: String in failures:
		push_error(failure)
	print("Startup suite: %d failure(s)." % failures.size())
	quit(0 if failures.is_empty() else 1)
