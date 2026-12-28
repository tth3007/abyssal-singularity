extends SceneTree

const STARTUP_TEST = preload("res://tests/integration/test_startup.gd")
const BIG_NUMBER_TEST = preload("res://tests/unit/test_big_number.gd")
const CONFIG_TEST = preload("res://tests/integration/test_config.gd")
const RUNTIME_TEST = preload("res://tests/integration/test_game_runtime.gd")
const PRICING_TEST = preload("res://tests/unit/test_rune_upgrade_pricing.gd")
const PURCHASE_TEST = preload("res://tests/integration/test_rune_purchases.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var failures: PackedStringArray = await STARTUP_TEST.new().run(self)
	failures.append_array(BIG_NUMBER_TEST.new().run())
	failures.append_array(CONFIG_TEST.new().run())
	failures.append_array(RUNTIME_TEST.new().run())
	failures.append_array(PRICING_TEST.new().run())
	failures.append_array(PURCHASE_TEST.new().run())
	for failure: String in failures:
		push_error(failure)
	print("Startup, BigNumber, config, runtime, pricing and purchase suites: %d failure(s)." % failures.size())
	quit(0 if failures.is_empty() else 1)
