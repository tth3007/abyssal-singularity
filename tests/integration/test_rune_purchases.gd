extends RefCounted


func run() -> PackedStringArray:
	var failures := PackedStringArray()
	var catalog := ConfigService.new().load_catalog()
	if catalog == null:
		return ["Purchase tests could not load the project config."]
	_check_rejected_and_exact_purchases(catalog, failures)
	_check_bulk_and_cap(catalog, failures)
	_check_saved_prices(catalog, failures)
	_check_large_balance(catalog, failures)
	_check_multiple_production(catalog, failures)
	_check_all_runes(catalog, failures)
	return failures


func _check_rejected_and_exact_purchases(catalog: ConfigCatalog, failures: PackedStringArray) -> void:
	var state := GameBootstrap.create_state(catalog)
	var manager := GameManagerNode.new()
	GameBootstrap.start_with_catalog(manager, catalog, state)
	var notices: Array[Dictionary] = []
	var reentrant: Array[PurchaseResult] = []
	manager.state_changed.connect(func() -> void:
		notices.append(manager.snapshot())
		reentrant.append(manager.buy_levels("blood", "x1"))
		manager._process(1.0)
	)
	if manager.buy_levels("blood", "max").error_code != PurchaseResult.Code.INSUFFICIENT_ESSENCE:
		failures.append("Buy Max must reject an empty wallet.")
	state.economy.essence = BigNumber.parse("99.9999")
	var before := manager.snapshot()
	if manager.buy_rune("flame").error_code != PurchaseResult.Code.INSUFFICIENT_ESSENCE \
			or manager.buy_rune("absent").error_code != PurchaseResult.Code.UNKNOWN_RUNE \
			or manager.buy_rune("blood").error_code != PurchaseResult.Code.ALREADY_UNLOCKED \
			or manager.buy_levels("flame", "x1").error_code != PurchaseResult.Code.LOCKED \
			or manager.buy_levels("blood", "x2").error_code != PurchaseResult.Code.INVALID_MODE \
			or manager.snapshot() != before or not notices.is_empty():
		failures.append("Rejected purchase commands must preserve the snapshot and emit no signal.")

	state.economy.essence = BigNumber.parse("100")
	if manager.buy_rune("light").error_code != PurchaseResult.Code.LOCKED:
		failures.append("Rune unlock skipped predecessor.")
	if not manager.buy_rune("flame").ok or notices.size() != 1:
		failures.append("An exact unlock should commit and publish once.")
	else:
		var flame: Dictionary = notices[0].runes.flame
		if not flame.unlocked or flame.level != 1 or flame.phase != 0.0:
			failures.append("Unlocked Flame did not start at level one and phase zero.")
		_expect_value(flame.power, "7.5", "Power at unlock", failures)
		_expect_value(flame.mastery, "0", "Mastery at unlock", failures)
		_expect_value(notices[0].economy.essence, "0", "Exact unlock debit", failures)
		if reentrant[0].error_code != PurchaseResult.Code.UNAVAILABLE:
			failures.append("A purchase observer must not reenter GameManager mutations.")

	state.economy.essence = BigNumber.parse("5.9999")
	before = manager.snapshot()
	if manager.buy_levels("blood", "x1").error_code != PurchaseResult.Code.INSUFFICIENT_ESSENCE \
			or manager.snapshot() != before or notices.size() != 1:
		failures.append("A purchase just below the single-level price must have no effects.")
	state.economy.essence = BigNumber.parse("6")
	var bought := manager.buy_levels("blood", "x1")
	if not bought.ok or bought.levels_bought != 1 or notices.size() != 2:
		failures.append("A single-level purchase at exact price should commit and publish once.")
	else:
		_expect_value(notices[1].economy.essence, "0", "Exact single-level debit", failures)
		if notices[1].runes.blood.level != 2 or manager.snapshot() != notices[1]:
			failures.append("Observers must see the new level and debit in the same snapshot.")
	manager.free()


func _check_bulk_and_cap(catalog: ConfigCatalog, failures: PackedStringArray) -> void:
	var state := GameBootstrap.create_state(catalog)
	var manager := GameManagerNode.new()
	GameBootstrap.start_with_catalog(manager, catalog, state)
	state.economy.essence = BigNumber.parse("12.54")
	if manager.buy_levels("blood", "x10").error_code != PurchaseResult.Code.INSUFFICIENT_ESSENCE:
		failures.append("An unaffordable fixed bulk must reject the whole purchase.")
	var bought := manager.buy_levels("blood", "max")
	if not bought.ok or bought.levels_bought != 2 or manager.snapshot().runes.blood.level != 3:
		failures.append("Buy Max must buy exactly the affordable two levels.")
	_expect_value(manager.snapshot().economy.essence, "0", "Exact bulk debit", failures)
	state.economy.essence = BigNumber.parse("1000")
	if manager.buy_levels("blood", "x10").levels_bought != 10:
		failures.append("x10 should buy ten levels when the full batch is affordable.")
	state.economy.essence = BigNumber.parse("1e8")
	if manager.buy_levels("blood", "x100").levels_bought != 87:
		failures.append("x100 should clamp to the remaining levels at the cap.")
	var before := manager.snapshot()
	if before.runes.blood.level != 100 \
			or manager.buy_levels("blood", "max").error_code != PurchaseResult.Code.LEVEL_CAP \
			or manager.snapshot() != before:
		failures.append("A capped Rune must reject further purchases without mutation.")
	manager.free()


func _check_large_balance(catalog: ConfigCatalog, failures: PackedStringArray) -> void:
	var state := GameBootstrap.create_state(catalog)
	state.runes.blood.ascension = 500
	var pricing := GameBootstrap.create_pricing(catalog)
	var first := pricing.first_cost(catalog.rune("blood").base_upgrade_cost, 1, 500)
	state.economy.essence = pricing.bulk_cost(first, 2)
	var manager := GameManagerNode.new()
	GameBootstrap.start_with_catalog(manager, catalog, state)
	var bought := manager.buy_levels("blood", "max")
	if bought.levels_bought != 2 or manager.snapshot().runes.blood.level != 3:
		failures.append("Buy Max must remain affordable and bounded above 1e308.")
	_expect_value(manager.snapshot().economy.essence, "0", "Large balance after debit", failures)
	manager.free()


func _check_multiple_production(catalog: ConfigCatalog, failures: PackedStringArray) -> void:
	var state := GameBootstrap.create_state(catalog)
	state.economy.essence = BigNumber.parse("100")
	var manager := GameManagerNode.new()
	GameBootstrap.start_with_catalog(manager, catalog, state)
	manager._process(0.125)
	if not manager.buy_rune("flame").ok:
		failures.append("Unable to unlock the second Rune for the production fixture.")
	manager._process(0.125)
	_expect_income(manager.snapshot().economy.essence, 0.6, "First two-Rune tick", failures)
	manager._process(14.75)
	var boundary := manager.snapshot()
	_expect_income(boundary.economy.essence, 36.0, "Two-Rune income at cycle boundary", failures)
	_expect_value(boundary.runes.blood.power, "1", "Blood Power after one cycle", failures)
	_expect_value(boundary.runes.flame.power, "7.5", "Flame Power at first cycle", failures)
	_expect_value(boundary.runes.flame.mastery, "1", "Flame mastery at first cycle", failures)
	_expect_value(boundary.runes.light.mastery, "0", "Locked Rune mastery", failures)
	manager._process(0.25)
	_expect_income(manager.snapshot().economy.essence, 36.6, "Income after both cycles", failures)
	manager.free()


func _check_all_runes(catalog: ConfigCatalog, failures: PackedStringArray) -> void:
	var state := GameBootstrap.create_state(catalog)
	var manager := GameManagerNode.new()
	GameBootstrap.start_with_catalog(manager, catalog, state)
	for id: String in catalog.rune_ids():
		if id == "blood":
			continue
		state.economy.essence = catalog.rune(id).unlock_cost
		if not manager.buy_rune(id).ok:
			failures.append("Unable to unlock %s at its exact configured cost." % id)
		_expect_value(manager.snapshot().economy.essence, "0", "%s unlock debit" % id, failures)
	manager._process(120.25)
	# One frame runs at most FRAME_STEP_LIMIT ticks. Empty frames drain the rest.
	for frame: int in ceili(120.25 / catalog.game.tick_seconds / GameRuntime.FRAME_STEP_LIMIT):
		manager._process(0.0)
	var snapshot := manager.snapshot()
	for id: String in snapshot.runes:
		var cycles := floori(120.25 / catalog.rune(id).base_period)
		var rune: Dictionary = snapshot.runes[id]
		_expect_value(rune.mastery, str(cycles), "%s mastery after 120.25s" % id, failures)
		var expected_power := catalog.rune(id).base_power
		var power := BigNumber.deserialize(rune.power)
		if power == null or absf(power.log10() - expected_power.log10()) > 1e-12:
			failures.append("%s Power differs from expected %s after 120.25s." % [id, expected_power])
	manager.free()


func _expect_income(actual: Dictionary, expected: float, label: String, failures: PackedStringArray) -> void:
	var number := BigNumber.deserialize(actual)
	# Flame's 1/15 cycles per second introduces decimal rounding before each tick.
	if number == null or absf(number.log10() - log(expected) / log(10.0)) > 1e-13:
		failures.append("%s: expected %.15f, got %s." % [label, expected, actual])


func _expect_value(
		actual: Dictionary, expected: String, label: String, failures: PackedStringArray
) -> void:
	var number := BigNumber.deserialize(actual)
	if number == null or number.compare(BigNumber.parse(expected)) != 0:
		failures.append("%s: expected %s, got %s." % [label, expected, actual])


func _check_saved_prices(catalog: ConfigCatalog, failures: PackedStringArray) -> void:
	var state := GameBootstrap.create_state(catalog)
	var manager := GameManagerNode.new()
	GameBootstrap.start_with_catalog(manager, catalog, state)
	var base := BigNumber.parse("6")
	var pricing := GameBootstrap.create_pricing(catalog)
	var handler := RunePurchaseHandler.new(pricing)
	var counts := {"x1": 1, "x10": 10, "x100": 100}
	for level: int in range(1, 100):
		var first := pricing.first_cost(base, level, 0)
		for mode: String in counts:
			var count := mini(counts[mode], 100 - level)
			var price := pricing.bulk_cost(first, count)
			var saved := BigNumber.deserialize(price.serialize())
			var quote := handler.quote_levels(mode, level, 0, base, saved)
			var label := "Level %d %s" % [level, mode]
			if not quote.result.ok or quote.cost.serialize() != price.serialize():
				failures.append(label + " changed the quoted price after restore.")
			for balance: BigNumber in [price, saved]:
				state.economy.essence = balance
				state.runes.blood.level = level
				if not _debits_exactly(manager, state, mode, count):
					failures.append(label + " incorrect fixed or Buy Max debit.")
			if not _rejects_lower_neighbor(pricing, first, saved, count, 100 - level):
				failures.append(label + " failed one decimal unit below the price.")
	manager.free()


func _debits_exactly(manager: GameManagerNode, state: GameState, mode: String, count: int) -> bool:
	var level := state.runes.blood.level
	var balance := state.economy.essence
	for purchase: String in [mode, "max"]:
		state.runes.blood.level = level
		state.economy.essence = balance
		var result := manager.buy_levels("blood", purchase)
		if not result.ok or result.levels_bought != count or state.runes.blood.level != level + count \
				or state.economy.essence.serialize() != {"m": "0", "e": "0"}:
			return false
	return true


func _rejects_lower_neighbor(
		pricing: RuneUpgradePricing, first: BigNumber, price: BigNumber, count: int, limit: int
) -> bool:
	var data := price.serialize()
	var digits := String(data.m).replace(".", "").rpad(15, "0").to_int()
	var exponent := String(data.e).to_int() - 14
	if digits == 100_000_000_000_000:
		digits *= 10
		exponent -= 1
	var below := BigNumber.parse("%de%d" % [digits - 1, exponent])
	var wallet := EconomyState.new()
	wallet.essence = below
	return pricing.affordable_levels(first, below, limit) == count - 1 \
			and not wallet.spend_essence(price) and wallet.essence == below
