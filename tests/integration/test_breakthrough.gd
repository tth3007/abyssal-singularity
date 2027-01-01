extends RefCounted

const OFFLINE := preload("res://tests/integration/offline_comparison.gd")

const FIXTURES := preload("res://scripts/core/qa/qa_fixtures.gd")
const CODE := ProgressionResult.Code
const NOW := 5000

var _catalog := ConfigService.new().load_catalog("res://data", true)
var _codec := SaveCodec.new(_catalog, GameBootstrap.create_pricing(_catalog))
var _directory: String
var _failures := PackedStringArray()


func run(directory: String) -> PackedStringArray:
	_directory = directory
	_numeric()
	_transaction()
	_boundary()
	_milestones()
	_final_transaction()
	_passive()
	_offline()
	return _failures


func _numeric() -> void:
	var handler := _catalog.breakthrough
	for value: String in ["0", "1e37", "9.99999999999999e37"]:
		var quote := handler.preview(10, BigNumber.parse(value), 0, 0, 0)
		_check(quote.error_code == CODE.BELOW_THRESHOLD and quote.reward == 0, "Closed at " + value)
	var bands := {"1e38": 2, "9.99999999999999e40": 2, "1e41": 4, "1e46": 6, "1e62": 10,
		"1e10000000000000036": 199999998, "1e10000000000000037": 200000000, "1e9223372036854775807": 6074000998}
	for value: String in bands:
		var expected: int = bands[value]
		var quote := handler.preview(10, BigNumber.parse(value), 0, 0, 0)
		_check(quote.ok and quote.reward == expected, "Exact band " + value + " got " + str(quote.reward))
	for count: int in 10:
		var gate := "1e%d" % (38 + 2 * count)
		var open := handler.preview(10, BigNumber.parse(gate), count, 0, 0)
		var closed := handler.preview(10, BigNumber.parse("9.99999999999999e%d" % (37 + 2 * count)), count, 0, 0)
		_check(open.ok and open.reward == 2 + count and open.threshold == BigNumber.parse(gate).serialize()
			and closed.error_code == CODE.BELOW_THRESHOLD, "Gate and Matter scale after %d Breakthroughs" % count)
		_check(_catalog.cycle_gates.next(0, count).threshold.compare(BigNumber.parse("1e%d" % (12 + 2 * count))) == 0
			and _catalog.cycle_gates.next(99, count).third.compare(BigNumber.parse("1e%d" % (31 + 2 * count))) == 0,
			"Rebirth gates scale after %d Breakthroughs" % count)
	var essence := BigNumber.parse("1e43")
	var limit := BreakthroughHandler.LIMIT
	_check(handler.preview(10, essence, 1, limit - 6, 0).ok
		and handler.preview(10, essence, 1, limit - 5, 0).error_code == CODE.NUMERIC_LIMIT
		and handler.preview(10, essence, 1, 0, limit).error_code == CODE.NUMERIC_LIMIT, "Exact wallet and revision limits")
	_check(not handler.preview(9, essence, 0, 0, 0).ok, "Current cycle required")


func _fixture() -> GameState:
	var state := FIXTURES.scenario(_catalog, "ts10-transcendence")
	state.economy.essence = BigNumber.parse("1e64")
	state.awakening.purchased_pairs = ["frost_storm", "shadow_soul"]
	state.resonance_links = ["shadow_soul", "frost_storm"]
	state.awakening.purchased_forms = ["luan_chuyen"]
	state.awakening.selected = "luan_chuyen"
	state.awakening.slots = _catalog.awakening.forms.luan_chuyen.slots.duplicate()
	state.awakening.ranks.blood = 1
	state.soul_upgrades.multiplier = 2
	state.talents = ["huyet_no"]
	state.buy_mode = "max"
	state.reduced_motion = true
	for rune: RuneState in state.runes.values():
		rune.ascension = 5
	state.runes.blood.phase = 0.75
	state.runes.blood.level = 50
	state.runes.blood.mastery = BigNumber.parse("1e309")
	state.runes.blood.mastery_lifetime = BigNumber.parse("1e309")
	return state


func _transaction() -> void:
	var state := _fixture()
	var raw: Dictionary = JSON.parse_string(_codec.encode(state, NOW, 0.125))
	var original := JSON.stringify(raw)
	_write(SaveService.MAIN, original)
	var game := _boot()
	var quote := game.preview_breakthrough()
	var rank := game.preview_awakening(AwakeningQuote.Action.RANK, "blood")
	var talent := game.preview_talent(TalentSystem.RESPEC)
	var rebirth := game.preview_rebirth()
	_check(rank.ok and talent.ok and quote.ok and quote.reward == 10 and rebirth.ok, "Live V2 quotes")
	var events: Array[int] = []
	game.state_changed.connect(func() -> void: events.append(game.breakthrough(quote).error_code))
	_write(SaveService.TEMP, "external change")
	_check(game.breakthrough(quote).error_code == CODE.SAVE_FAILED and events.is_empty()
		and game._state.snapshot() == state.snapshot() and game._state.talents == state.talents
		and _read(SaveService.MAIN) == original, "Write failure leaves state, revision and main intact")
	DirAccess.remove_absolute(_directory.path_join(SaveService.TEMP))
	_check(game.breakthrough(quote).ok and events == [CODE.UNAVAILABLE], "Only one commit with reentrant listener")
	_check(game.confirm_awakening(rank).error_code == CODE.STALE_QUOTE and game.confirm_talent(talent).error_code == CODE.STALE_QUOTE
		and game.rebirth(rebirth).error_code == CODE.STALE_QUOTE and game.breakthrough(quote).error_code == CODE.STALE_QUOTE,
		"Every old quote invalidated")
	_check(_read(SaveService.BACKUP) == original, "Backup is byte-identical V2")
	var after := game.snapshot()
	game.free()
	game = _boot()
	_check(game.snapshot() == after and game.breakthrough(quote).error_code == CODE.STALE_QUOTE, "No replay on reload")
	_verify_reset(game, state)
	game.free()
	_write(SaveService.MAIN, "{")
	var recovery := SaveService.new(_codec, _directory).load_game()
	_check(recovery.code == SaveResult.Code.RECOVERED_BACKUP and recovery.state.snapshot() == state.snapshot(),
		"Recover complete original without mixing in a reward")
	_cleanup()


func _verify_reset(game: GameManagerNode, before: GameState) -> void:
	var state := game._state
	var build := state.awakening
	_check(state.breakthroughs == 1 and state.dark_matter == 10 and build.ts == 0 and build.revision == 1
		and state.rebirth_count == before.rebirth_count and state.reduced_motion and state.buy_mode == "max"
		and game._runtime.simulation_remainder() == 0.125, "Permanent access, wallet, history and settings")
	_check(state.talents == before.talents and state.soul_upgrades.is_empty() and state.economy.snapshot() == EconomyState.new().snapshot()
		and build.purchased_pairs.is_empty() and build.purchased_forms.is_empty() and build.ranks.is_empty()
		and build.legacy_pairs.is_empty() and state.resonance_links.is_empty()
		and build.selected == "tu_linh" and build.slots == before.awakening.slots, "Lower build and safe preferences")
	for id: String in state.runes:
		var initial := RuneState.initial(_catalog.rune(id))
		initial.mastery = before.runes[id].mastery
		initial.mastery_lifetime = before.runes[id].mastery_lifetime
		_check(initial.snapshot() == state.runes[id].snapshot(), "Rune resets and keeps Mastery " + id)
	_check(game.ui_snapshot("x1", "singularity").access.talent and game._runtime.transcended()
		and game.preview_talent("purchase", "cuong_nang").ok and game.mastery_detail("blood").bonus == 0.2
		and game._runtime.resonance_bonuses().active.is_empty() and not game.preview_breakthrough().ok, "Talents and Mastery survive while the lower build relocks")
	state.economy.essence = BigNumber.parse("1e325")
	_check(not game.preview_breakthrough().ok, "Lifetime never substitutes for current TS")
	var fresh := state.simulation_copy()
	fresh.rebirth_count = 10
	var next := FIXTURES.edit(_catalog, fresh, "cycle", "10")
	_check(next != null and next.rebirth_count == 20 and next.dark_matter == 10, "GM can stage the next cycle")


func _boundary() -> void:
	var state := _fixture()
	state.rebirth_count = 90
	state.breakthroughs = 8
	state.dark_matter = 32
	var game := GameManagerNode.new()
	GameBootstrap.start_with_catalog(game, _catalog, state)
	var before := game.preview_breakthrough()
	_check(game.set_reduced_motion(false).ok and game.breakthrough(before).error_code == CODE.STALE_QUOTE,
		"Revision invalidates an otherwise identical quote")
	var stale := game.preview_breakthrough()
	state.economy.essence = BigNumber.parse("1e57")
	_check(game.breakthrough(stale).error_code == CODE.STALE_QUOTE, "Reward band changed without a command")
	_check(game.breakthrough(game.preview_breakthrough()).ok and state.breakthroughs == 9 and state.dark_matter == 52,
		"Ninth lower reset credits existing wallet")
	game.free()
	state = _fixture()
	state.rebirth_count = 110
	for count: int in [9, 10]:
		state.breakthroughs = count
		game = GameManagerNode.new()
		GameBootstrap.start_with_catalog(game, _catalog, state)
		var original := game.snapshot()
		_check(game.preview_breakthrough().ok == (count == 9) and not game.breakthrough(stale).ok
			and original == game.snapshot(),
			"Final transaction and post-Convergence are guarded")
		game.free()
	state.breakthroughs = 1
	var raw: Dictionary = JSON.parse_string(_codec.encode(state, NOW, 0.0))
	for amount: Variant in ["-1", "00", "1.0", 1, "9007199254740992", "9223372036854775809"]:
		raw.singularity.dark_matter = amount
		_check(_codec.decode(JSON.stringify(raw)).state == null, "Reject noncanonical wallet " + str(amount))
	raw.singularity.dark_matter = "1"
	for count: Variant in [-1, 0, 0.5, 11, "1"]:
		raw.singularity.count = count
		_check(_codec.decode(JSON.stringify(raw)).state == null, "Reject invalid count " + str(count))


func _milestones() -> void:
	var rules := _catalog.breakthrough
	for count: int in range(11):
		var stages := [1, 2, 3, 4, 5, 7, 10]
		var rows := rules.milestones(count)
		for index: int in stages.size():
			_check(rows[index].stage == stages[index] and (rows[index].status == "reached") == (count >= stages[index]),
				"Count-derived milestone %d at %d" % [index, count])
	var state := GameBootstrap.create_state(_catalog)
	state.economy.essence = BigNumber.parse("1000")
	var game := GameManagerNode.new()
	GameBootstrap.start_with_catalog(game, _catalog, state)
	var baseline := game.ui_snapshot("x10", "runes")
	_check(not baseline.access.singularity and not baseline.access.eclipse and baseline.singularity.secret_seals == "0"
		and baseline.singularity.matter_remainder == 0.0, "Fresh game starts locked with no gifts")
	state.breakthroughs = 1
	var first := game.ui_snapshot("x10", "runes")
	var income := BigNumber.deserialize(baseline.stats.income).mul(BigNumber.parse("1.875"))
	_check(BigNumber.deserialize(first.stats.income).compare(income) == 0
		and first.rune_actions == baseline.rune_actions, "First stage only changes income")
	state.breakthroughs = 2
	var second := game.ui_snapshot("x10", "runes")
	var cost := BigNumber.deserialize(first.rune_actions.blood.cost).mul(BigNumber.parse("0.9"))
	var actual := BigNumber.deserialize(second.rune_actions.blood.cost)
	_check(absf(actual.log10() - cost.log10()) < 1e-12 and BigNumber.deserialize(second.stats.income).compare(income.mul(BigNumber.parse("1.5"))) == 0
		and first.rune_actions.flame == second.rune_actions.flame, "Single discount on bulk only")
	var expected := state.economy.essence.sub(actual)
	_check(game.buy_levels("blood", "x10").ok and state.economy.essence.compare(expected) == 0,
		"Bulk quote matches actual spend")
	game.free()
	state = _fixture()
	state.resonance_links = ["shadow_soul"]
	state.economy.essence = BigNumber.parse("1e49")
	state.breakthroughs = 3
	game = GameManagerNode.new()
	GameBootstrap.start_with_catalog(game, _catalog, state)
	var before := game.preview_rebirth()
	state.breakthroughs = 4
	var after := game.preview_rebirth()
	state.breakthroughs = 9
	_check(before.ok and after.ok and before.reward.compare(BigNumber.parse("44")) == 0
		and after.reward.compare(BigNumber.parse("55")) == 0
		and game.preview_rebirth().reward.compare(after.reward) == 0, "Soul factor applied once before floor")
	state.awakening.purchased_forms.append("ngung_hon")
	state.awakening.selected = "ngung_hon"
	state.awakening.slots = _catalog.awakening.forms.ngung_hon.slots.duplicate()
	_check(game.preview_rebirth().reward.compare(BigNumber.parse("55")) == 0
		and is_equal_approx(game._runtime.resonance_bonuses().exponent, 0.008), "The last form adds exponent, not Soul Stones")
	game.free()


func _final_transaction() -> void:
	var state := _fixture()
	state.breakthroughs = 9
	state.dark_matter = 22
	state.rebirth_count = 100
	var raw: Dictionary = JSON.parse_string(_codec.encode(state, NOW, 0.125))
	var original := JSON.stringify(raw)
	raw.singularity.secret_seals = "10"
	_check(_codec.decode(JSON.stringify(raw)).state == null, "No seal gift before final stage")
	_write(SaveService.MAIN, original)
	var game := _boot()
	var quote := game.preview_breakthrough()
	_check(quote.ok and quote.is_final and quote.seal_gift == 10 and game._state.snapshot() == state.snapshot()
		and not game.ui_snapshot("x1", "singularity").access.eclipse, "Loading grants no gift")
	_write(SaveService.TEMP, "external change")
	_check(game.breakthrough(quote).error_code == CODE.SAVE_FAILED and game._state.snapshot() == state.snapshot()
		and _read(SaveService.MAIN) == original, "Final save failure rolls back both wallets and stage")
	DirAccess.remove_absolute(_directory.path_join(SaveService.TEMP))
	_check(game.breakthrough(quote).ok and _read(SaveService.BACKUP) == original, "Atomic V2 backup and final commit")
	var expected := state.progression_copy()
	expected.breakthroughs = 10
	expected.dark_matter = 55
	expected.secret_seals = 10
	_check(game._state.snapshot() == expected.snapshot() and game._state.talents == state.talents
		and game._state.buy_mode == state.buy_mode and game._runtime.simulation_remainder() == 0.125
		and game.ui_snapshot("x1", "singularity").access.eclipse, "Retain exact build and grant once")
	_check(not game.breakthrough(quote).ok and not game.preview_breakthrough().ok, "No eleventh breakthrough")
	game.free()
	game = _boot()
	_check(not game.breakthrough(quote).ok and game._state.snapshot() == expected.snapshot(), "No grant on reload")
	var ascension := expected.simulation_copy()
	ascension.runes.blood = ascension.runes.blood.reset_progress(true, 5)
	ascension.runes.blood.level = GameBootstrap.create_pricing(_catalog).level_cap(5)
	var lower := GameManagerNode.new()
	GameBootstrap.start_with_catalog(lower, _catalog, ascension)
	_check(lower.ascend("blood").ok and lower.snapshot().singularity == expected.singularity_snapshot(),
		"Ascension remains available after Convergence")
	lower.free()
	_check(game.rebirth(game.preview_rebirth()).ok and game._state.awakening.ts == 11
		and game._state.rebirth_count == 101 and game._state.secret_seals == 10
		and game.ui_snapshot("x1", "singularity").access.eclipse and not game.preview_breakthrough().ok,
		"Voluntary Rebirth still possible and permanent gates survive")
	game.free()
	_write(SaveService.MAIN, "{")
	var backup := SaveService.new(_codec, _directory).load_game()
	_check(backup.code == SaveResult.Code.RECOVERED_BACKUP and backup.state.snapshot() == expected.snapshot(),
		"Recovery restores full converged snapshot")
	_cleanup()
	expected.secret_seals = 0
	_check(_codec.decode(_codec.encode(expected, NOW, 0.0)).state.secret_seals == 0, "No refill of spent seals")
	for value: Variant in [1, "01", "-1", "9007199254740992"]:
		raw = JSON.parse_string(_codec.encode(expected, NOW, 0.0))
		raw.singularity.secret_seals = value
		_check(_codec.decode(JSON.stringify(raw)).state == null, "Reject malformed seal wallet")
	expected.matter_remainder = 1.0
	_check(_codec.decode(_codec.encode(expected, NOW, 0.0)).state == null, "Reject invalid fraction")


func _passive() -> void:
	var state := FIXTURES.scenario(_catalog, "convergence-ready")
	state.economy.essence = BigNumber.parse("1e62")
	var rules := _catalog.breakthrough
	var limit := BreakthroughHandler.LIMIT
	_check(rules.passive_rate(9, state.economy.essence) == 0.0 and rules.passive_rate(10, BigNumber.new()) == 0.0
		and rules.passive_rate(10, BigNumber.parse("9.99999999999999e37")) == 0.0
		and rules.passive_rate(10, BigNumber.parse("1e38")) == 0.1
		and rules.preview(10, state.economy.essence, 9, 0, 0, limit - 9).error_code == CODE.NUMERIC_LIMIT,
		"Passive threshold and final gift overflow")
	state.breakthroughs = 10
	state.secret_seals = 10
	state.matter_remainder = 0.375
	_write(SaveService.MAIN, _codec.encode(state, NOW, 0.125))
	var game := _boot(5)
	_write(SaveService.TEMP, "external change")
	while game.is_catching_up():
		game._process(0.0)
	_check(game._state.snapshot() == state.snapshot() and game.offline_matter == 0
		and _codec.decode(_read(SaveService.MAIN)).saved_at_unix == NOW,
		"Failed catch-up rolls back credit, remainder and checkpoint")
	DirAccess.remove_absolute(_directory.path_join(SaveService.TEMP))
	game.retry_offline()
	var online := GameBootstrap.create_runtime(_catalog, state, 0.125)
	online.advance(5.0)
	while game.is_catching_up():
		game._process(0.0)
	_check(OFFLINE.same_progress(game.snapshot(), online.snapshot()) and game.offline_matter == 2 and state.dark_matter == 11
		and state.matter_remainder == 0.875 and state.economy.essence.compare(BigNumber.parse("1e62")) == 0,
		"Exact start-balance rate, online/offline parity and no debit")
	game.free()
	game = _boot(5)
	_check(not game.is_catching_up() and OFFLINE.same_progress(game.snapshot(), online.snapshot()), "No offline replay after save")
	game.free()
	_cleanup()
	var decimal := state.simulation_copy()
	decimal.economy.essence = BigNumber.parse("1e53")
	decimal.matter_remainder = 0.0
	GameBootstrap.create_runtime(_catalog, decimal).advance(2.25)
	var restored := _codec.decode(_codec.encode(decimal, NOW, 0.0)).state
	_check(restored != null and restored.matter_remainder == 0.9 and restored.dark_matter == 11,
		"Nine tenths preserved exactly across save")
	GameBootstrap.create_runtime(_catalog, restored).advance(7.75)
	_check(restored.dark_matter == 15 and restored.matter_remainder == 0.0,
		"Forty decimal ticks yield four, not three with a delayed carry")
	state.economy.essence = BigNumber.parse("1e37")
	state.runes.blood.ascension = 8
	online.advance(0.25)
	_check(state.matter_remainder == 0.875 and state.economy.essence.compare(BigNumber.parse("1e38")) > 0,
		"Threshold crossing applies next tick, Essence uncapped")
	online.advance(0.25)
	_check(state.matter_remainder > 0.875, "Following tick sees higher Essence")
	state.dark_matter = limit - 1
	state.economy.essence = BigNumber.parse("1e9223372036854775807")
	_check(online.advance(1.0) == 4 and state.dark_matter == limit and state.matter_remainder >= 0
		and state.matter_remainder < 1 and state.secret_seals == 10, "Finite passive saturates without overflow")


func _offline() -> void:
	var state := _fixture()
	state.breakthroughs = 1
	state.dark_matter = 50
	_write(SaveService.MAIN, _codec.encode(state, NOW, 0.125))
	var game := _boot(2)
	var online := GameBootstrap.create_runtime(_catalog, state, 0.125)
	_check(game.is_catching_up() and game.breakthrough(null).error_code == CODE.UNAVAILABLE, "No commands during catch-up")
	while game.is_catching_up():
		game._process(0.0)
	online.advance(2.0)
	_check(OFFLINE.same_progress(game.snapshot(), online.snapshot()) and game.preview_breakthrough().ok
		and game.snapshot().singularity == state.singularity_snapshot(), "No automatic reset or credit")
	game.free()
	_cleanup()


func _boot(elapsed := 0) -> GameManagerNode:
	var game := GameManagerNode.new()
	var status := GameBootstrap.start_from_storage(game, _catalog, _directory, func() -> int: return NOW + elapsed)
	_check(status == SaveResult.Code.LOADED, "Load through production bootstrap")
	return game


func _write(name: String, text: String) -> void:
	var file := FileAccess.open(_directory.path_join(name), FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _read(name: String) -> String:
	return FileAccess.get_file_as_string(_directory.path_join(name))


func _cleanup() -> void:
	for file: String in [SaveService.MAIN, SaveService.BACKUP]:
		DirAccess.remove_absolute(_directory.path_join(file))


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)
