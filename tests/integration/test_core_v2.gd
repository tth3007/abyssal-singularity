extends RefCounted

const GM := preload("res://scripts/core/qa/qa_fixtures.gd")
var _catalog := ConfigService.new().load_catalog("res://data", true)
var _failures := PackedStringArray()


func run() -> PackedStringArray:
	_first_purchase()
	_attribution()
	_snapshot_gates()
	return _failures


func _first_purchase() -> void:
	var state := GameBootstrap.create_state(_catalog)
	var game := GameManagerNode.new()
	GameBootstrap.start_with_catalog(game, _catalog, state)
	var view := game.ui_snapshot("x1", "runes")
	_equal(view.stats.income, "0.7", "initial rate")
	_check(not view.rune_income.has("flame"), "sealed Rune contributes nothing")
	game._process(15.0)
	_check(game.buy_levels("blood", "x1").ok, "exact fresh first purchase")
	view = game.ui_snapshot("x1", "runes")
	_equal(view.runes.blood.power, "1.085", "immediate Power")
	_equal(view.stats.income, "0.77469", "level two")
	_check(is_equal_approx(view.stats.speed, 0.102), "continuous speed")
	game._process(15.0)
	_equal(game.ui_snapshot("x1", "runes").stats.income, "0.77469", "no cycle growth")
	state.economy.essence = BigNumber.parse("1e30")
	_check(not game.ui_snapshot("max", "runes").rune_actions.light.allowed
		and not game.buy_rune("light").ok, "predecessor required even when affordable")
	game.free()


func _attribution() -> void:
	var state := GM.scenario(_catalog, "ts10-transcendence")
	state.breakthroughs = 10
	state.rebirth_count = 100
	state.purification.energy = BigNumber.parse("99")
	state.soul_upgrades.multiplier = 1
	state.soul_upgrades.exponent = 1
	for rune: RuneState in state.runes.values():
		rune.ascension = 0
		rune.mastery = BigNumber.new()
	var game := GameManagerNode.new()
	GameBootstrap.start_with_catalog(game, _catalog, state)
	var view := game.ui_snapshot("x1", "runes")
	_equal(view.stats.multiplier, "21", "K includes Soul and Energy once")
	var raw := 0.1 + 0.5 + 5.5 + 60 + 675 + 7200 + 80000 + 875000 + 9700000 + 1.3e10 / 120
	var expected := (raw * 21.0) ** 1.01 * 1.2 * 1.25 * 1.5 ** 10
	var total := BigNumber.deserialize(view.stats.income)
	_check(absf(total.log10() - log(expected) / log(10.0)) < 1e-12, "modifier order and count bonus")
	var sum := BigNumber.new()
	for id: String in view.rune_income:
		sum = sum.add(BigNumber.deserialize(view.rune_income[id]))
	_check(absf(sum.log10() - total.log10()) < 1e-12, "attribution sums to header")
	var ratio := BigNumber.deserialize(view.rune_income.flame).div(BigNumber.deserialize(view.rune_income.blood))
	_check(is_equal_approx(ratio.log10(), log(5.0) / log(10.0)), "raw share includes Power and Speed")
	game.free()


func _snapshot_gates() -> void:
	var state := GM.scenario(_catalog, "convergence-ready")
	state.breakthroughs = 10
	state.economy.essence = BigNumber.parse("1e37")
	state.runes.blood.ascension = 10
	state.matter_remainder = 0.75
	state.purification.owned[3] = BigNumber.parse("10")
	var runtime := GameBootstrap.create_runtime(_catalog, state)
	var income := BigNumber.deserialize(runtime.display_stats().income)
	var after := state.simulation_copy()
	var offline := runtime.fork_for_elapsed(after, 28800)
	_check(not offline.has_failed() and after.dark_matter == state.dark_matter
		and after.matter_remainder == 0.75, "no mid-interval passive unlock")
	_check(after.purification.energy.compare(BigNumber.parse("288")) == 0
		and after.economy.essence.compare(state.economy.essence.add(income.mul(BigNumber.parse("28800")))) == 0,
		"Energy cannot amplify its own offline interval")
	_check(offline.advance(0.25) == 1 and after.matter_remainder != 0.75, "gate opens next tick")


func _equal(value: Dictionary, expected: String, label: String) -> void:
	_check(BigNumber.deserialize(value).compare(BigNumber.parse(expected)) == 0, label)


func _check(ok: bool, label: String) -> void:
	if not ok:
		_failures.append("Core V2: " + label)
