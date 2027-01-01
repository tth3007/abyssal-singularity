extends RefCounted
## Owner-approved 2027-01-01 rules: Ascension rank cap, kept layers and older saves.

const CODE := ProgressionResult.Code
const FIXTURES := preload("res://scripts/core/qa/qa_fixtures.gd")

var _catalog := ConfigService.new().load_catalog("res://data", true)
var _codec := SaveCodec.new(_catalog, GameBootstrap.create_pricing(_catalog))
var _failures := PackedStringArray()


func run() -> PackedStringArray:
	_rank_cap()
	_gates_fit_rank_cap()
	_reward_rounding()
	_reward_bands()
	_breakthrough_growth()
	_talent_points_after_reset()
	_older_saves()
	return _failures


func _rank_cap() -> void:
	var caps := [4, 4, 4, 5, 5, 5, 6, 6, 6, 7, 7]
	var next_stages := [3, 3, 3, 6, 6, 6, 9, 9, 9, 0, 0]
	var pricing := GameBootstrap.create_pricing(_catalog)
	for count: int in caps.size():
		var cap: int = caps[count]
		_check(_catalog.ascension.rank_cap(count) == cap, "Rank cap after %d Breakthroughs" % count)
		var state := GameBootstrap.create_state(_catalog)
		state.breakthroughs = count
		var game := _start(state)
		state.runes.blood.ascension = cap - 1
		state.runes.blood.level = pricing.level_cap(cap - 1)
		_check(game.ascend("blood").ok and state.runes.blood.ascension == cap, "Reach rank %d" % cap)
		_check(not game.ui_snapshot("x1", "runes").rune_actions.blood.rank_maxed
			and game.preview_ascension("blood").error_code == CODE.BELOW_CAP, "Levels continue at the last rank")
		state.runes.blood.level = pricing.level_cap(cap)
		state.economy.essence = BigNumber.parse("1e200")
		var before := game.snapshot()
		var row: Dictionary = game.ui_snapshot("max", "runes").rune_actions.blood
		_check(row.rank_limit == 7 and row.next_rank_stage == next_stages[count], "Next cap after %d" % count)
		_check(row.maxed and row.rank_maxed and row.rank_cap == cap and not row.ascend_allowed
			and game.ascend("blood").error_code == CODE.ASCENSION_CAP
			and game.buy_levels("blood", "max").error_code == PurchaseResult.Code.LEVEL_CAP
			and game.snapshot() == before, "A finished Rune stops at rank %d" % cap)
		game.free()


func _gates_fit_rank_cap() -> void:
	for ts: int in 10:
		var gate := _catalog.cycle_gates.next(ts, 0)
		_check(maxi(gate.all_ascended, gate.subset_ascended) <= _catalog.ascension.rank_cap(0),
			"Rebirth %d needs no rank above the first cap" % (ts + 1))


# 6 × 2 × 1.4 × 1.25 is 21 but evaluates to 20.999999999999996 in floats.
func _reward_rounding() -> void:
	var source := CycleRebirth.Inputs.new()
	source.ts = 4
	source.lifetime = 4
	source.essence = BigNumber.parse("1e26")
	source.balance = BigNumber.new()
	source.rune_count = 10
	for index: int in 10:
		source.ascensions.append(2)
	source.pair_reward = 1.0
	source.talent_reward = 1.0 + 0.15 + 0.25
	source.array_reward = 1.25
	var quote := CycleRebirth.new(_catalog.cycle_gates).preview(source)
	_check(quote.ok and quote.reward.compare(BigNumber.parse("21")) == 0
		and quote.base_reward == 6 and quote.band_factor == 2.0, "Whole rewards survive fractional factors")
	source.talent_reward = 1.0
	source.array_reward = 1.0
	source.ts = 3
	source.form_active = true
	source.essence = BigNumber.parse("1e24")
	quote = CycleRebirth.new(_catalog.cycle_gates).preview(source)
	_check(quote.ok and quote.reward.compare(BigNumber.parse("7")) == 0, "5 × 1.5 floors to 7")


func _reward_bands() -> void:
	var state := GameBootstrap.create_state(_catalog)
	state.breakthroughs = 1
	var game := _start(state)
	for step: Array in [["1e13", [false, false, false]], ["1e14", [true, false, false]],
			["9.99e14", [true, false, false]], ["1e15", [true, true, false]], ["1e16", [true, true, true]]]:
		state.economy.essence = BigNumber.parse(step[0])
		var quote := game.preview_rebirth()
		_check(quote.base_reward == 3
			and quote.bands.map(func(band: Dictionary) -> float: return band.factor) == [1.0, 1.5, 2.0]
			and quote.bands.map(func(band: Dictionary) -> bool: return band.reached) == step[1]
			and quote.bands.map(func(band: Dictionary) -> Dictionary: return band.essence) == ["1e14", "1e15", "1e16"].map(
				func(text: String) -> Dictionary: return BigNumber.parse(text).serialize()),
			"Reward bands at %s Essence, gate still locked" % step[0])
	game.free()


func _breakthrough_growth() -> void:
	var caps := [4, 4, 4, 5, 5, 5, 6, 6, 6, 7, 7]
	for count: int in 11:
		var state := GameBootstrap.create_state(_catalog)
		state.breakthroughs = count
		var game := _start(state)
		var quote := game.preview_breakthrough()
		_check(not quote.ok and quote.gate_growth == BigNumber.parse("100").serialize()
			and quote.income_growth == 1.5, "Growth is readable while the gate is closed")
		_check_stage(quote.now, count, caps[count])
		if count == 10:
			_check(quote.after.is_empty(), "Nothing follows Convergence")
		else:
			_check_stage(quote.after, count + 1, caps[count + 1])
		game.free()
	var ready := FIXTURES.scenario(_catalog, "ts10-transcendence")
	ready.economy.essence = BigNumber.parse("1e38")
	var played := _start(ready)
	var before := BigNumber.deserialize(played.ui_snapshot("x1", "runes").stats.income)
	var shown := played.preview_breakthrough()
	# Keep the same build so only the permanent Breakthrough factor changes.
	ready.breakthroughs = 1
	var income := BigNumber.deserialize(played.ui_snapshot("x1", "runes").stats.income)
	_check(absf(income.log10() - before.log10() - log(shown.after.income_factor / shown.now.income_factor) / log(10.0)) < 1e-9,
		"The previewed factor is the income change that the player gets")
	played.free()


func _check_stage(values: Dictionary, count: int, rank_cap: int) -> void:
	var label := "Stage %d: " % count
	_check(is_equal_approx(values.income_factor, pow(1.5, count) * (1.25 if count > 0 else 1.0)), label + "income")
	_check(values.rank_cap == rank_cap, label + "rank cap")
	_check(values.rebirth_threshold == BigNumber.parse("1e%d" % (12 + count * 2)).serialize(), label + "Rebirth gate")
	_check(values.matter_factor == (count + 2 if count < 10 else 0), label + "Matter factor")
	_check(values.threshold == (BigNumber.parse("1e%d" % (38 + count * 2)).serialize() if count < 10 else {}),
		label + "Breakthrough gate")


func _talent_points_after_reset() -> void:
	var state := FIXTURES.scenario(_catalog, "ts10-transcendence")
	state.awakening.ts = 20
	state.rebirth_count = 20
	state.economy.essence = BigNumber.parse("1e40")
	state.talents = ["huyet_no", "cuong_nang", "thoi_luu", "thien_pha", "gia_toc"]
	var game := _start(state)
	var quote := game.preview_breakthrough()
	_check(quote.talents_lost == ["gia_toc"], "The quote names each Talent that will be returned")
	_check(game.breakthrough(quote).ok, "Breakthrough with five points at cycle 20")
	_check(state.talents == ["huyet_no", "cuong_nang", "thoi_luu", "thien_pha"]
		and _catalog.talents.valid_allocations(0, 1, state.talents),
		"Points from extra cycles return, newest node first")
	_check(game.preview_breakthrough().talents_lost.is_empty(), "No warning when every Talent is kept")
	_check(_codec.decode(_codec.encode(state, 1, 0.0)).state != null, "Kept Talents load at cycle 0")
	_check(game.ui_snapshot("x1", "runes").access.talent and game.confirm_talent(game.preview_talent("respec")).ok
		and game.ui_snapshot("x1", "talent").talent.available == 4, "Talents stay usable below cycle 10")
	game.free()


func _older_saves() -> void:
	var state := GameBootstrap.create_state(_catalog)
	state.breakthroughs = 1
	state.dark_matter = 3
	state.rebirth_count = 15
	state.awakening.ts = 5
	state.awakening.purchased_pairs = ["frost_storm", "shadow_soul"]
	state.awakening.purchased_forms = ["luan_chuyen"]
	state.economy.soul_shards = BigNumber.parse("37")
	for rune: RuneState in state.runes.values():
		rune.unlocked = true
	state.runes.blood.ascension = 6
	state.runes.blood.level = 30
	state.runes.blood.mastery = BigNumber.parse("40")
	state.runes.blood.mastery_lifetime = BigNumber.parse("5200")
	var loaded := _codec.decode(_codec.encode(state, 1, 0.0)).state
	_check(loaded != null and loaded.economy.soul_shards.compare(BigNumber.parse("37")) == 0
		and loaded.awakening.purchased_pairs == state.awakening.purchased_pairs
		and loaded.awakening.purchased_forms == state.awakening.purchased_forms,
		"Older saves keep Soul Stones, pairs and forms")
	if loaded == null:
		return
	var game := _start(loaded)
	_check(loaded.runes.blood.mastery.compare(BigNumber.parse("5200")) == 0
		and game.mastery_detail("blood").bonus == 0.1, "Mastery cleared by an older Breakthrough returns")
	_check(loaded.runes.blood.ascension == 6 and game.buy_levels("blood", "x1").error_code \
		== PurchaseResult.Code.INSUFFICIENT_ESSENCE, "A rank above the cap stays and can still level")
	loaded.runes.blood.level = GameBootstrap.create_pricing(_catalog).level_cap(6)
	_check(game.ascend("blood").error_code == CODE.ASCENSION_CAP, "It cannot Ascend further")
	_check(game.preview_rebirth().requirements[0].required == BigNumber.parse("1e27").serialize(),
		"The running cycle uses the scaled gate")
	game.free()


func _start(state: GameState) -> GameManagerNode:
	var game := GameManagerNode.new()
	GameBootstrap.start_with_catalog(game, _catalog, state)
	return game


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures.append("Balance rules: " + message)
