extends RefCounted

const GM := preload("res://scripts/core/qa/qa_fixtures.gd")
const CODE := ProgressionResult.Code
const NOW := 1_800_000_000
const REALM := "star_realm"

var _failures := PackedStringArray()
var _catalog: ConfigCatalog
var _codec: SaveCodec
var _directory: String


func run(directory: String) -> PackedStringArray:
	_directory = directory
	var service := ConfigService.new()
	_catalog = service.load_catalog("res://data", true)
	if _catalog == null:
		return service.errors()
	_codec = SaveCodec.new(_catalog, GameBootstrap.create_pricing(_catalog))
	_prices()
	_tier_rates()
	_first_breakthrough_and_chain()
	_persistence()
	_capped_resume()
	_offline_snapshot()
	_cleanup()
	return _failures


func _prices() -> void:
	var rules := _catalog.purification
	var state := PurificationState.new()
	var ids := PurificationState.TIERS
	var initial: Array[int] = [10, 5, 2, 1]
	var second: Array[int] = [16, 8, 4, 2]
	for index: int in ids.size():
		_check(rules.preview(state, true, ids[index], 0, 0).cost == initial[index], "Initial tier price")
		state.bought[index] = 1
		_check(rules.preview(state, true, ids[index], 0, 0).cost == second[index], "Round final tier price")
	state.bought[3] = 78
	var quote := rules.preview(state, true, "crystal", PurificationSystem.WALLET_LIMIT, 0)
	_check(quote.ok and quote.cost == 8_343_699_359_066_056, "Exact price near integer wallet limit")
	state.bought[3] = 79
	_check(rules.preview(state, true, "crystal", PurificationSystem.WALLET_LIMIT, 0).error_code == CODE.NUMERIC_LIMIT,
		"Reject price beyond wallet precision")
	_check(is_finite(rules.amplification(BigNumber.parse("9e9223372036854775807"))),
		"Amplification is finite for huge Energy")


func _tier_rates() -> void:
	var state := GM.scenario(_catalog, "dark-hall-ready")
	state.purification.owned.fill(BigNumber.parse("1000"))
	var game := GameManagerNode.new()
	GameBootstrap.start_with_catalog(game, _catalog, state)
	var tiers: Dictionary = game.ui_snapshot("x1", "singularity").purification.tiers
	var expected: Array[String] = ["4", "3", "2", "1"]
	for index: int in PurificationState.TIERS.size():
		var id: String = PurificationState.TIERS[index]
		_check(_equals(BigNumber.deserialize(tiers[id].output_per_second), expected[index]), "Rate of " + id)
	game._process(0.25)
	var chain := state.purification
	_check(_equals(chain.owned[0], "1000") and _equals(chain.owned[1], "1001")
		and _equals(chain.owned[2], "1000.75") and _equals(chain.owned[3], "1000.5")
		and _equals(chain.energy, "0.25"), "One tick uses the four starting balances")
	game.free()


func _first_breakthrough_and_chain() -> void:
	var state := GM.scenario(_catalog, "ts10-transcendence")
	state.economy.essence = BigNumber.parse("1e62")
	var game := GameManagerNode.new()
	GameBootstrap.start_with_catalog(game, _catalog, state)
	_check(game.preview_purification(REALM).error_code == CODE.LOCKED, "No purchase before first breakthrough")
	_check(game.breakthrough(game.preview_breakthrough()).ok and state.dark_matter == 10, "First breakthrough funds tier IV")
	_check(game.preview_purification("unknown").error_code == CODE.INVALID_TARGET, "Reject unknown tier")
	var quote := game.preview_purification(REALM)
	_check(quote.ok and game.buy_purification(quote).ok and state.dark_matter == 0, "Debit once and buy tier IV")
	_check(game.buy_purification(quote).error_code == CODE.STALE_QUOTE and state.purification.bought[0] == 1,
		"Reject replay of a spent quote")
	var ids := PurificationState.TIERS
	var expected: Array[String] = ["1e-3", "7.5e-7", "3.75e-10", "9.375e-14"]
	for index: int in ids.size():
		var before := game._runtime.display_stats()
		var previous_essence := state.economy.essence
		game._process(0.25)
		var produced := state.purification.energy if index == 3 else state.purification.owned[index + 1]
		_check(_equals(produced, expected[index]), "First output of " + ids[index])
		if index < 3:
			var downstream := state.purification.energy if index == 2 else state.purification.owned[index + 2]
			_check(_equals(downstream, "0"), "No same-tick cascade past " + ids[index])
		else:
			var gain := state.economy.essence.sub(previous_essence)
			_check(gain.compare(BigNumber.deserialize(before.income).mul(BigNumber.parse("0.25"))) == 0,
				"First Energy credit does not amplify its own tick")
	var view: Dictionary = game.ui_snapshot("x1", "singularity").purification
	_check(view.unlocked and view.amplification > 1.0 and view.tiers.nebula.bought == "0"
		and game.preview_purification("nebula").cost == 5, "Passive ownership never raises cost")
	view.tiers.star_realm.bought = "99"
	_check(state.purification.bought[0] == 1, "View is detached")
	_check(BigNumber.deserialize(game._runtime.display_stats().multiplier).compare(BigNumber.parse("7")) > 0,
		"Derived multiplier uses credited Energy")
	var chain := state.purification.snapshot()
	state.runes.blood.level = GameBootstrap.create_pricing(_catalog).level_cap(0)
	_check(game.ascend("blood").ok and state.purification.snapshot() == chain, "Ascension preserves the chain")
	state.awakening.ts = 10
	state.rebirth_count = 20
	state.economy.essence = BigNumber.parse("1e40")
	_check(game.breakthrough(game.preview_breakthrough()).ok and state.purification.snapshot() == chain,
		"Lower breakthrough preserves the chain")
	game.free()


func _persistence() -> void:
	var state := GM.scenario(_catalog, "convergence-ready")
	for rune: RuneState in state.runes.values():
		rune.ascension = 5
	var original := _codec.encode(state, NOW, 0.125)
	_write(SaveService.MAIN, original)
	var restored := _codec.decode(original)
	_check(restored.state.snapshot() == state.snapshot() and restored.remainder == 0.125,
		"V2 keeps wallet, clock and existing progress")
	var game := _boot(NOW)
	var quote := game.preview_purification("star_orb")
	var before := game.snapshot()
	_write(SaveService.TEMP, "external change")
	_check(game.buy_purification(quote).error_code == CODE.SAVE_FAILED and game.snapshot() == before,
		"Failed save rolls back count and balance")
	DirAccess.remove_absolute(_directory.path_join(SaveService.TEMP))
	var events: Array[int] = []
	game.state_changed.connect(func() -> void: events.append(game.buy_purification(quote).error_code))
	_check(game.buy_purification(quote).ok and events == [CODE.UNAVAILABLE]
		and FileAccess.get_file_as_string(_directory.path_join(SaveService.BACKUP)) == original,
		"Purchase commits once, retaining original V2 backup")
	game._process(1.0)
	var chain: Dictionary = game.snapshot().purification
	_check(game.breakthrough(game.preview_breakthrough()).ok and game.snapshot().purification == chain,
		"Final breakthrough preserves owned tiers and Energy")
	var after := game.snapshot()
	game.free()
	game = _boot(NOW)
	_check(game.snapshot() == after, "Reload preserves chain fractions and purchase count")
	_check(game.rebirth(game.preview_rebirth()).ok and game.snapshot().purification == chain,
		"Rebirth preserves Tịnh Hóa")
	var current: Dictionary = JSON.parse_string(_codec.encode(game._state, NOW, 0.0))
	current.purification.tiers.star_orb.owned = BigNumber.new().serialize()
	_check(_codec.decode(JSON.stringify(current)).code == SaveResult.Code.CORRUPT,
		"Reject owned quantity below paid count")
	game.free()
	_cleanup()


func _capped_resume() -> void:
	var seed := GM.scenario(_catalog, "dark-hall-ready")
	seed.purification.owned.fill(BigNumber.parse("1"))
	seed.purification.bought.fill(1)
	seed.purification.energy = BigNumber.parse("7.25")
	# V2 saves contain balances and counts, never the producer rates.
	var initial := _codec.encode(seed, NOW, 0.125)
	_write(SaveService.MAIN, initial)
	var game := _boot(NOW + 9 * 3600)
	_check(game.is_catching_up() and game._state.snapshot() == seed.snapshot(),
		"Load preserves saved balances until the first offline commit")
	game._process(0.0)
	var chain := game._state.purification
	_check(not game.is_catching_up() and _equals(chain.owned[0], "1") and _equals(chain.owned[1], "116.2")
		and _equals(chain.owned[2], "87.4") and _equals(chain.owned[3], "58.6")
		and _equals(chain.energy, "36.05") and _equals(game.offline_energy, "28.8"),
		"First resume applies current rates to just eight hours of saved holdings")
	var committed := game.snapshot()
	game.free()
	game = _boot(NOW + 9 * 3600)
	_check(not game.is_catching_up() and game.snapshot() == committed
		and FileAccess.get_file_as_string(_directory.path_join(SaveService.BACKUP)) == initial,
		"Reload retains the original backup and does not replay the capped interval")
	game.free()
	_cleanup()


func _offline_snapshot() -> void:
	var seed := GM.scenario(_catalog, "convergence-ready")
	seed.breakthroughs += 1
	seed.dark_matter = 50
	var game := GameManagerNode.new()
	GameBootstrap.start_with_catalog(game, _catalog, seed)
	_check(game.buy_purification(game.preview_purification(REALM)).ok
		and game.buy_purification(game.preview_purification("crystal")).ok, "Prepare offline fixture through commands")
	var initial := _codec.encode(seed, NOW, 0.125)
	_write(SaveService.MAIN, initial)
	game.free()

	var online_state := _codec.decode(initial).state
	var runtime := GameBootstrap.create_runtime(_catalog, online_state, 0.125)
	runtime.advance(2.0)
	var offline := _boot(NOW + 2)
	_check(offline.is_catching_up() and offline.buy_purification(null).error_code == CODE.UNAVAILABLE,
		"Catch-up locks purchase")
	_check(FileAccess.get_file_as_string(_directory.path_join(SaveService.MAIN)) == initial,
		"Pending catch-up leaves stored snapshot intact")
	for attempt: int in 8:
		if not offline.is_catching_up():
			break
		offline._process(0.0)
	_check(not offline.is_catching_up() and _equals(offline._state.purification.energy, "0.002")
		and _equals(offline._state.purification.owned[1], "0.008")
		and _equals(offline._state.purification.owned[2], "0")
		and online_state.purification.owned[2].compare(BigNumber.new()) > 0
		and offline._runtime.simulation_remainder() == 0.125,
		"Offline never cascades but online produces downstream tiers")
	var committed := _codec.decode(FileAccess.get_file_as_string(_directory.path_join(SaveService.MAIN)))
	_check(committed.saved_at_unix == NOW + 2 and committed.state.snapshot() == offline._state.snapshot(),
		"Catch-up commits Energy, progress and timestamp together")
	offline.free()


func _boot(timestamp: int) -> GameManagerNode:
	var game := GameManagerNode.new()
	_check(GameBootstrap.start_from_storage(game, _catalog, _directory, func() -> int: return timestamp)
		== SaveResult.Code.LOADED, "Boot through production save path")
	return game


func _write(name: String, contents: String) -> void:
	var file := FileAccess.open(_directory.path_join(name), FileAccess.WRITE)
	file.store_string(contents)
	file.close()


func _cleanup() -> void:
	for file: String in [SaveService.MAIN, SaveService.BACKUP, SaveService.TEMP]:
		if FileAccess.file_exists(_directory.path_join(file)):
			DirAccess.remove_absolute(_directory.path_join(file))


func _equals(number: BigNumber, expected: String) -> bool:
	return number.compare(BigNumber.parse(expected)) == 0


func _check(condition: bool, detail: String) -> void:
	if not condition:
		_failures.append(detail)
