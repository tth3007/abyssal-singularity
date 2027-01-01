extends RefCounted


func run() -> PackedStringArray:
	var failures := PackedStringArray()
	var catalog := ConfigService.new().load_catalog()
	if catalog == null:
		return ["Runtime tests could not load the project config."]
	_check_tick_order(catalog, failures)
	_check_first_upgrade(catalog, failures)
	_check_frame_partitioning(catalog, failures)
	_check_frame_step_limit(catalog, failures)
	_check_batched_cycles(catalog, failures)
	_check_periods(catalog, failures)
	_check_rune_order(catalog, failures)
	_check_failed_tick(catalog, failures)
	_check_notifications(catalog, failures)
	return failures


func _check_tick_order(catalog: ConfigCatalog, failures: PackedStringArray) -> void:
	var runtime := GameBootstrap.create_runtime(catalog)
	var initial := runtime.snapshot()
	var blood: Dictionary = initial.runes.blood
	var unlocked := 0
	for rune: Dictionary in initial.runes.values():
		if rune.unlocked:
			unlocked += 1
	if initial.runes.size() != 10 or unlocked != 1 or not blood.unlocked \
			or blood.level != 1 or blood.ascension != 0:
		failures.append("A new game must start with only Blood Rune unlocked at level 1.")
	_expect_value(initial.economy.essence, "0", "Starting Essence", failures)
	_expect_value(blood.power, "1", "Starting Blood Power", failures)
	_expect_value(blood.mastery, "0", "Starting mastery", failures)
	if blood.phase != 0.0:
		failures.append("Blood Rune must start at phase zero.")

	if runtime.advance(0.125) != 0 or runtime.snapshot() != initial:
		failures.append("A partial tick must leave game state untouched.")
	if runtime.advance(0.125) != 1:
		failures.append("Two half ticks must commit one fixed tick.")
	var first := runtime.snapshot()
	_expect_value(first.economy.essence, "0.175", "First tick Essence", failures)
	if first.runes.blood.phase != 0.025:
		failures.append("First tick must advance Blood Rune to phase 0.025.")

	if runtime.advance(0.75) != 3:
		failures.append("A frame covering three ticks must commit all three.")
	if runtime.advance(9.0) != 36:
		failures.append("The remaining nine seconds must commit 36 ticks.")
	var cycle := runtime.snapshot()
	_expect_value(cycle.economy.essence, "7", "Essence on the first cycle boundary", failures)
	_expect_value(cycle.runes.blood.power, "1", "Power after the first cycle", failures)
	_expect_value(cycle.runes.blood.mastery, "1", "Mastery after the first cycle", failures)
	if cycle.runes.blood.phase != 0.0:
		failures.append("A completed cycle must wrap Blood Rune back to phase zero.")
	runtime.advance(0.25)
	_expect_value(runtime.snapshot().economy.essence, "7.175", "Essence after the boundary", failures)


func _check_first_upgrade(catalog: ConfigCatalog, failures: PackedStringArray) -> void:
	var manager := GameManagerNode.new()
	GameBootstrap.start_with_catalog(manager, catalog, GameBootstrap.create_state(catalog))
	manager._process(8.5)
	if manager.buy_levels("blood", "x1").error_code != PurchaseResult.Code.INSUFFICIENT_ESSENCE:
		failures.append("The first active-policy upgrade must remain unaffordable at 8.5 seconds.")
	manager._process(0.25)
	if not manager.buy_levels("blood", "x1").ok or manager.snapshot().runes.blood.level != 2:
		failures.append("The first active-policy upgrade must be affordable at 8.75 seconds.")
	manager.free()


func _check_frame_partitioning(catalog: ConfigCatalog, failures: PackedStringArray) -> void:
	var whole := GameBootstrap.create_runtime(catalog)
	var split := GameBootstrap.create_runtime(catalog)
	var split_steps := 0
	for frame: int in 25:
		split_steps += split.advance(0.1)
	if whole.advance(2.5) != 10 or split_steps != 10 or whole.snapshot() != split.snapshot():
		failures.append("Different frame sizes must produce identical state after ten ticks.")
	whole.advance(0.125)
	for elapsed: float in [0.0, -1.0, INF, NAN]:
		if whole.advance(elapsed) != 0:
			failures.append("Invalid elapsed time must not commit a tick.")
	if whole.advance(0.125) != 1 or split.advance(0.25) != 1:
		failures.append("Invalid elapsed time must preserve a pending half tick.")
	if whole.snapshot() != split.snapshot():
		failures.append("Invalid elapsed time changed the fixed-tick result.")


func _check_frame_step_limit(catalog: ConfigCatalog, failures: PackedStringArray) -> void:
	var limited := GameBootstrap.create_runtime(catalog)
	var whole := GameBootstrap.create_runtime(catalog)
	var limit := GameRuntime.FRAME_STEP_LIMIT
	if limited.advance(0.0) != 0 or limited.advance(0.25 * (limit + 40), limit) != limit:
		failures.append("A frame must stop at the step limit and keep the rest.")
	if limited.advance(0.0) != 40 or whole.advance(0.25 * (limit + 40)) != limit + 40 \
			or limited.snapshot() != whole.snapshot() or limited.advance(0.0) != 0:
		failures.append("Draining the limited frame must match one unbounded advance.")


func _check_batched_cycles(catalog: ConfigCatalog, failures: PackedStringArray) -> void:
	var blood := catalog.rune("blood")
	var config := catalog.economy
	var production := RuneProductionSystem.new(
		blood, config.speed_per_level, config.power_growth, catalog.ascension.ascension_gain_factor, GameBootstrap.create_pricing(catalog).steps
	)
	var current := RuneState.new(blood.base_power, 0.25)
	var near_boundary := production.after_tick(current, 0.7499999999999998)
	if near_boundary == null or near_boundary.mastery.compare(BigNumber.new()) != 0:
		failures.append("A fractional phase below one must not award a cycle.")
	var advanced := production.after_tick(current, 1_000_000.5)
	if advanced == null:
		failures.append("Rune production could not advance a million cycles in one step.")
		return
	_expect_value(advanced.mastery.serialize(), "1000000", "Batched mastery", failures)
	_expect_value(production.power(advanced.level, advanced.ascension).serialize(), "1", "Batched Power", failures)
	if advanced.phase != 0.75 or current.phase != 0.25:
		failures.append("Batched production must preserve the fraction and leave input state intact.")


func _check_failed_tick(catalog: ConfigCatalog, failures: PackedStringArray) -> void:
	var economy := catalog.economy
	var state := GameBootstrap.create_state(catalog)
	state.runes.flame.unlocked = true
	state.runes.flame.level = 3
	var gain_factor := catalog.ascension.ascension_gain_factor
	var production: Dictionary[String, RuneProductionSystem] = {
		"blood": RuneProductionSystem.new(
			catalog.rune("blood"), economy.speed_per_level, economy.power_growth, gain_factor, GameBootstrap.create_pricing(catalog).steps
		),
		"flame": RuneProductionSystem.new(
			catalog.rune("flame"), economy.speed_per_level,
			BigNumber.parse("9e9223372036854775807"), gain_factor, GameBootstrap.create_pricing(catalog).steps
		),
	}
	var clock := GameClock.new(30.0)
	var runtime := GameRuntime.new(
		state, clock, EconomyIncomeSystem.new(economy), production, SoulUpgradeEffects.new([])
	)
	var initial := runtime.snapshot()
	if runtime.advance(30.0) != 0 or not runtime.has_failed():
		failures.append("An overflowing Power update must fail the complete tick.")
	if runtime.snapshot() != initial or clock.remainder_seconds != 30.0:
		failures.append("A failed Rune update must preserve Essence, Rune state and elapsed time.")


func _check_notifications(catalog: ConfigCatalog, failures: PackedStringArray) -> void:
	var manager := GameManagerNode.new()
	GameBootstrap.start_with_catalog(manager, catalog, GameBootstrap.create_state(catalog))
	var notifications: Array[Dictionary] = []
	manager.state_changed.connect(func() -> void:
		notifications.append(manager.snapshot())
		manager._process(1.0)
	)
	manager._process(0.125)
	if not notifications.is_empty():
		failures.append("A partial tick must not publish a state change.")
	manager._process(9.875)
	if notifications.size() != 1:
		failures.append("Committed ticks must publish once and suppress reentrant advancement.")
	else:
		var notified := notifications[0]
		_expect_value(notified.economy.essence, "7", "Published Essence", failures)
		_expect_value(notified.runes.blood.power, "1", "Published Blood Power", failures)
		notified.economy.essence.m = "999"
		notified.runes.blood.mastery.e = "99"
		notified.runes.erase("blood")
		var current := manager.snapshot()
		_expect_value(current.economy.essence, "7", "Isolated Essence", failures)
		_expect_value(current.runes.blood.mastery, "1", "Isolated mastery", failures)
	manager.free()


func _expect_value(
		actual: Dictionary, expected: String, label: String, failures: PackedStringArray
) -> void:
	var observed := BigNumber.deserialize(actual)
	var target := BigNumber.parse(expected)
	if observed == null or observed.compare(target) != 0:
		failures.append("%s: expected %s, got %s." % [label, expected, actual])


func _check_periods(catalog: ConfigCatalog, failures: PackedStringArray) -> void:
	var config := catalog.economy
	var step := catalog.game.tick_seconds
	var expected_periods := {
		"blood": 10, "flame": 15, "light": 20, "nature": 30, "frost": 40,
		"storm": 50, "shadow": 65, "soul": 80, "time": 100, "void": 120,
	}
	for id: String in catalog.rune_ids():
		var rune := catalog.rune(id)
		if rune.base_period != float(expected_periods[id]):
			failures.append("%s does not use its approved V15 base period." % id)
		var production := RuneProductionSystem.new(
			rune, config.speed_per_level, config.power_growth, catalog.ascension.ascension_gain_factor, GameBootstrap.create_pricing(catalog).steps
		)
		var state := RuneState.new(rune.base_power)
		var ticks := roundi(rune.base_period / step)
		for tick: int in range(1, ticks * 100 + 1):
			state = production.after_tick(state, production.speed(1) * step)
			if tick == ticks - 1:
				var saved: Dictionary = JSON.parse_string(JSON.stringify(state.snapshot()))
				state = RuneState.new(
					BigNumber.deserialize(saved.power), saved.phase, BigNumber.deserialize(saved.mastery)
				)
				if state.mastery.compare(BigNumber.new()) != 0:
					failures.append(id + " earned mastery early.")
			if tick % ticks == 0:
				var expected := BigNumber.parse(str(roundi(float(tick) / ticks)))
				if state.phase != 0.0 or state.mastery.compare(expected) != 0:
					failures.append("%s missed the boundary at tick %d." % [id, tick])
					break
				if tick == ticks and state.base_power.compare(rune.base_power) != 0:
					failures.append(id + " cycle changed Power")


func _check_rune_order(catalog: ConfigCatalog, failures: PackedStringArray) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 500
	var ids := catalog.rune_ids()
	var reversed := ids.duplicate()
	reversed.reverse()
	var mismatches := 0
	for trial: int in 1000:
		var forward: Dictionary[String, RuneState] = {}
		var backward: Dictionary[String, RuneState] = {}
		for id: String in ids:
			var rune := RuneState.new(BigNumber.parse(str(rng.randf_range(1.0, 1e7))))
			rune.level = rng.randi_range(1, 100)
			forward[id] = rune
		for id: String in reversed:
			backward[id] = RuneState.new(forward[id].base_power)
			backward[id].level = forward[id].level
		var a := GameBootstrap.create_runtime(catalog, GameState.new(EconomyState.new(), forward))
		var b := GameBootstrap.create_runtime(catalog, GameState.new(EconomyState.new(), backward))
		if not _same_ticks(a, b, trial == 0):
			mismatches += 1
	if mismatches > 0:
		failures.append("%d/1000 permutations diverged (seed 500)." % mismatches)


func _same_ticks(a: GameRuntime, b: GameRuntime, check_chunks: bool) -> bool:
	if a.advance(0.25) != 1 or b.advance(0.25) != 1:
		return false
	# Disable JSON key sorting to expose differences in committed snapshot order.
	if JSON.stringify(a.snapshot(), "", false, true) != JSON.stringify(b.snapshot(), "", false, true):
		return false
	if check_chunks:
		for tick: int in 240:
			if a.advance(0.25) != 1:
				return false
		if b.advance(60.0) != 240 or a.snapshot() != b.snapshot():
			return false
	return true
