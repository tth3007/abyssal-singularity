extends SceneTree

const STARTUP_TEST = preload("res://tests/integration/test_startup.gd")
const BIG_NUMBER_TEST = preload("res://tests/unit/test_big_number.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var failures: PackedStringArray = await STARTUP_TEST.new().run(self)
	failures.append_array(BIG_NUMBER_TEST.new().run())
	for failure: String in failures:
		push_error(failure)
	print("Startup and BigNumber suites: %d failure(s)." % failures.size())
	quit(0 if failures.is_empty() else 1)
