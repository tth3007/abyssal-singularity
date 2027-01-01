extends RefCounted

const OFFLINE := preload("res://tests/integration/offline_comparison.gd")

const CODE := ProgressionResult.Code

var _catalog := ConfigService.new().load_catalog()
var _codec := SaveCodec.new(_catalog, GameBootstrap.create_pricing(_catalog))
var _failures := PackedStringArray()
var _utc := 100


func run(directory: String) -> PackedStringArray:
	_ascension()
	_rebirth_quotes()
	_shop()
	_effects()
	_storage_and_offline(directory)
	return _failures


func _ascension() -> void:
	var state := GameBootstrap.create_state(_catalog)
	var manager := _start(state)
	var rune := state.runes.blood
	rune.level = 99
	_check(manager.ascend("blood").error_code == CODE.BELOW_CAP, "Ascension below cap")
	_check(manager.ascend("flame").error_code == CODE.LOCKED, "Ascension locked Rune")
	_check(manager.ascend("missing").error_code == CODE.UNKNOWN_RUNE, "Ascension unknown Rune")
	rune.level = 100
	rune.mastery = BigNumber.parse("1e420")
	rune.phase = 0.95
	state.economy.essence = BigNumber.parse("123")
	state.economy.soul_shards = BigNumber.parse("7")
	state.soul_upgrades.ascension_gain = 1
	var before := state.snapshot()
	var quote := manager.preview_ascension("blood")
	_check(quote.ok and quote.next_level_cap == 125 and quote.next_ascension == 1, "Ascension preview cap")
	_check(is_equal_approx(quote.speed_before, 0.298) and quote.speed_after == quote.speed_before, "Ascension speed preview")
	var comparison := manager.ascension_comparison("blood")
	var ratio := BigNumber.deserialize(comparison.after.cost).div(BigNumber.deserialize(comparison.before.cost))
	_check(is_equal_approx(ratio.log10(), log(1.5) / log(10.0)), "Cost continuity at cap")
	_number(quote.power_after.div(quote.power_before), "2", "Power doubles at cap")
	_check(state.snapshot() == before and manager.ascend("blood").ok, "Ascension preview and command")
	var after := manager.snapshot()
	var blood: Dictionary = after.runes.blood
	_check(blood.unlocked and blood.level == 1 and blood.ascension == 1 and blood.phase == 0.0,
		"Ascension reset fields")
	_check(blood.power == quote.power_after.serialize() and blood.mastery == before.runes.blood.mastery,
		"Ascension power and mastery")
	before.runes.erase("blood")
	after.runes.erase("blood")
	_check(before == after, "Ascension touched other Rune or progression state")
	_check(manager.ascend("blood").error_code == CODE.BELOW_CAP, "Repeated Ascension")
	state.economy.essence = BigNumber.deserialize(comparison.after.cost)
	_check(manager.buy_levels("blood", "x1").ok, "Rune pricing after Ascension")
	_number(state.economy.essence, "0", "Ascension cost factor applied to Rune price")
	manager.free()


func _rebirth_quotes() -> void:
	var state := GameBootstrap.create_state(_catalog)
	var manager := _start(state)
	var cases := {
		"999999999999.999": "", "1e12": "1", "1000000000001": "1",
		"101593667325964": "1", "101593667325965": "2",
		"9.99999999999999e31": "999", "1e32": "1000", "1.00000000000001e32": "1000"
	}
	for input: String in cases:
		state.economy.essence = BigNumber.parse(input)
		var quote := manager.preview_rebirth()
		if cases[input] == "":
			_check(quote.error_code == CODE.BELOW_THRESHOLD and manager.rebirth().error_code == CODE.BELOW_THRESHOLD,
				"Rebirth below threshold")
		else:
			_number(quote.reward, cases[input], "Rebirth floor at " + input)
	state.economy.essence = BigNumber.parse("1e3012")
	var large := manager.preview_rebirth()
	_check(large.ok and large.reward.serialize().e == "450", "Rebirth reward above float range")
	state.rebirth_count = int(BigNumber.EXACT_FLOAT_LIMIT) - 1
	_check(manager.rebirth().error_code == CODE.NUMERIC_LIMIT, "Rebirth count overflow")
	manager.free()


func _shop() -> void:
	var state := GameBootstrap.create_state(_catalog)
	var manager := _start(state)
	var base_prices := {"multiplier": "1", "exponent": "8", "speed": "2", "ascension_gain": "2"}
	var second_prices := {"multiplier": "2", "exponent": "24", "speed": "4", "ascension_gain": "4"}
	_check(manager.buy_soul_upgrade("missing").error_code == CODE.UNKNOWN_UPGRADE, "Unknown Soul upgrade")
	for id: String in base_prices:
		var cost := BigNumber.parse(base_prices[id])
		state.economy.soul_shards = cost.sub(BigNumber.parse("0.000000000001"))
		var low := manager.preview_soul_upgrade(id)
		var before := manager.snapshot()
		_number(low.cost, base_prices[id], id + " base quote")
		_check(low.error_code == CODE.INSUFFICIENT_SHARDS and not manager.buy_soul_upgrade(id).ok
			and manager.snapshot() == before, id + " underpayment")
		state.economy.soul_shards = cost
		_check(manager.buy_soul_upgrade(id).ok and state.soul_upgrades.get(id) == 1, id + " exact purchase")
		_number(state.economy.soul_shards, "0", id + " wallet debit")
		_number(manager.preview_soul_upgrade(id).cost, second_prices[id], id + " next price")
		_check(not manager.buy_soul_upgrade(id).ok, id + " repeated purchase depleted wallet")
	state.soul_upgrades.exponent = 19
	state.economy.soul_shards = BigNumber.parse("9298091736")
	_check(manager.buy_soul_upgrade("exponent").ok and state.soul_upgrades.exponent == 20, "Exponent final level")
	_check(manager.buy_soul_upgrade("exponent").error_code == CODE.LEVEL_CAP, "Exponent cap")
	state.soul_upgrades.multiplier = 1100
	var large := manager.preview_soul_upgrade("multiplier")
	_check(large.cost != null and large.cost.serialize().e == "331", "Soul price above float range")
	state.economy.soul_shards = BigNumber.deserialize(large.cost.serialize())
	_check(manager.buy_soul_upgrade("multiplier").ok, "Large exact Soul debit")
	_number(state.economy.soul_shards, "0", "Large exact Soul balance")
	state.soul_upgrades.multiplier = int(BigNumber.EXACT_FLOAT_LIMIT) - 1
	_check(manager.buy_soul_upgrade("multiplier").error_code == CODE.NUMERIC_LIMIT, "Soul level overflow")
	manager.free()


func _effects() -> void:
	var state := GameBootstrap.create_state(_catalog)
	var manager := _start(state)
	state.runes.blood.ascension = 1
	state.runes.blood.phase = 0.975
	state.economy.soul_shards = BigNumber.parse("13")
	for id: String in ["multiplier", "exponent", "speed", "ascension_gain"]:
		_check(manager.buy_soul_upgrade(id).ok, "Effect purchase " + id)
	manager._process(0.25)
	var power := 1.085 ** 99 * 2.0 * 1.3
	var expected := (power * 0.298 * 1.2 * 10.5) ** 1.01 * 0.25
	_check(absf(state.economy.essence.log10() - log(expected) / log(10.0)) < 1e-12, "Start-of-tick effects")
	_check(is_equal_approx(state.runes.blood.phase, 0.0644), "Speed affects phase")
	_number(state.runes.blood.mastery, "1", "Boosted cycle retains mastery tracking")
	_check(manager.preview_rebirth().error_code == CODE.BELOW_THRESHOLD, "Soul effects do not alter Rebirth gate")
	manager.free()


func _storage_and_offline(directory: String) -> void:
	var main := directory.path_join(SaveService.MAIN)
	var temp := directory.path_join(SaveService.TEMP)
	var state := GameBootstrap.create_state(_catalog)
	state.runes.blood.level = 100
	state.runes.blood.phase = 0.4
	state.runes.flame.unlocked = true
	state.runes.flame.level = 12
	state.runes.flame.ascension = 2
	state.runes.void.mastery = BigNumber.parse("1e315")
	state.runes.blood.mastery = BigNumber.parse("74")
	state.economy.essence = BigNumber.parse("101593667325965")
	state.economy.soul_shards = BigNumber.parse("10")
	state.rebirth_count = 3
	state.resonance_links = ["blood_flame"]
	state.soul_upgrades = {"speed": 2, "multiplier": 1, "exponent": 1, "ascension_gain": 1}
	state.buy_mode = "max"
	state.reduced_motion = true
	_write(main, _codec.encode(state, _utc, 0.125))
	var manager := _boot(directory)
	var before := manager.snapshot()
	var counts: Array[int] = []
	manager.state_changed.connect(func() -> void: counts.append(1))
	_write(temp, '{"schema_version":2}')
	_check(manager.rebirth().error_code == CODE.SAVE_FAILED and manager.snapshot() == before
		and counts.is_empty(), "Failed reset writes must leave live state and events untouched")
	DirAccess.remove_absolute(temp)
	manager.rune_ascended.connect(func(id: String, level: int) -> void:
		var saved := _codec.decode(FileAccess.get_file_as_string(main))
		_check(id == "blood" and level == 1 and saved.state.runes.blood.ascension == 1
			and manager.rebirth().error_code == CODE.UNAVAILABLE, "Ascension save and event ordering")
	)
	_check(manager.ascend("blood").ok, "Persistent Ascension")
	manager.rebirth_completed.connect(func(reward: Dictionary) -> void:
		var saved := _codec.decode(FileAccess.get_file_as_string(main))
		_check(reward == BigNumber.parse("2").serialize() and saved.state.rebirth_count == 4
			and manager.buy_soul_upgrade("speed").error_code == CODE.UNAVAILABLE, "Rebirth save and event ordering")
	)
	_check(manager.rebirth().ok and counts.size() == 2, "Persistent Rebirth after retry")
	var reset := _codec.decode(FileAccess.get_file_as_string(main))
	_assert_reset(reset, state)
	_check(manager.rebirth().error_code == CODE.BELOW_THRESHOLD, "Duplicate Rebirth before restart")
	manager.free()
	manager = _boot(directory)
	_check(manager.rebirth().error_code == CODE.BELOW_THRESHOLD, "Duplicate Rebirth after restart")
	_check(manager.buy_soul_upgrade("speed").ok, "Persistent Soul purchase")
	manager.free()
	_assert_offline(directory, main)
	for slot: String in [SaveService.MAIN, SaveService.BACKUP, SaveService.TEMP]:
		var path := directory.path_join(slot)
		if FileAccess.file_exists(path):
			_check(DirAccess.remove_absolute(path) == OK, "Progression fixture cleanup")


func _assert_reset(reset: SaveResult, old: GameState) -> void:
	var start := GameBootstrap.create_state(_catalog)
	for id: String in start.runes:
		start.runes[id].mastery = old.runes[id].mastery
		_check(start.runes[id].snapshot() == reset.state.runes[id].snapshot(), id + " Rebirth reset matrix")
	_number(reset.state.economy.essence, "0", "Rebirth resets Essence")
	_number(reset.state.economy.soul_shards, "12", "Rebirth funds wallet once")
	_check(reset.state.rebirth_count == 4 and reset.state.soul_upgrades == old.soul_upgrades
		and reset.state.resonance_links == old.resonance_links and reset.state.buy_mode == old.buy_mode
		and reset.state.reduced_motion and reset.remainder == 0.125, "Rebirth preserves permanent state and tick remainder")


func _assert_offline(directory: String, main: String) -> void:
	var saved := _codec.decode(FileAccess.get_file_as_string(main))
	_check(saved.state.soul_upgrades.speed == 3, "Soul purchase persisted before restart")
	saved.state.runes.blood.level = 100
	saved.state.runes.blood.phase = 0.96
	saved.state.economy.essence = BigNumber.parse("1e12")
	_write(main, _codec.encode(saved.state, _utc, saved.remainder))
	var online := GameBootstrap.create_runtime(_catalog, saved.state, saved.remainder)
	_utc += 3
	var manager := _boot(directory)
	_check(manager.is_catching_up() and manager.ascend("blood").error_code == CODE.UNAVAILABLE
		and manager.rebirth().error_code == CODE.UNAVAILABLE and manager.buy_soul_upgrade("speed").error_code == CODE.UNAVAILABLE,
		"Catch-up locks progression commands")
	for frame: int in 20:
		if manager.is_catching_up():
			manager._process(0.0)
	online.advance(3.0)
	_check(not manager.is_catching_up() and OFFLINE.same_progress(online.snapshot(), manager.snapshot())
		and manager.preview_ascension("blood").ok and manager.preview_rebirth().ok,
		"Boosted offline ticks and no automatic reset")
	manager.free()


func _start(state: GameState) -> GameManagerNode:
	var manager := GameManagerNode.new()
	GameBootstrap.start_with_catalog(manager, _catalog, state)
	return manager


func _boot(directory: String) -> GameManagerNode:
	var manager := GameManagerNode.new()
	var status := GameBootstrap.start_from_storage(manager, _catalog, directory, func() -> int: return _utc)
	_check(status == SaveResult.Code.LOADED, "Progression fixture loads")
	return manager


func _write(path: String, data: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(data)
	file.close()


func _check(condition: bool, label: String) -> void:
	if not condition:
		_failures.append(label)


func _number(actual: BigNumber, expected: String, label: String) -> void:
	if actual == null or actual.compare(BigNumber.parse(expected)) != 0:
		_failures.append("%s expected %s, got %s" % [label, expected, actual.format() if actual != null else "null"])
