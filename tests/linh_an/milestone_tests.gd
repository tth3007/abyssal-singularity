class_name MilestoneTests
extends RefCounted

var _config := LinhAnConfigLoader.load_file().config
var _check: Callable


func run(assertion: Callable) -> bool:
	_check = assertion
	return _all_rewards() and _thresholds() and _priority() and _ascension_progress()


func _all_rewards() -> bool:
	var game := LinhAnGame.new(_config)
	# Delayed claims: every sigil has long since passed every milestone.
	for row: LinhAnState.Sigil in game.state.sigils.values():
		row.level = 300
		row.ascensions = 10
		row.phase_units = 9876
		row.stones = BigDecimal.parse("9007199254740993123456")
	var rewards := ["10", "100", "600", "1000", "3000", "8000"]
	var expected := game.state.snapshot(_config)
	for definition in _config.sigils:
		var id := definition.id
		for i in rewards.size():
			var quote := game.quote_claim()
			_check.call(LinhAnGame.can(quote) and quote.sigil_id == id and quote.milestone == i + 1
				and quote.reward.serialize() == rewards[i], "pending order and fixed reward " + id)
			quote.reward._digits[0] = 9 # A preview must not alias the reward table.
			_check.call(game.apply_claim(id, i + 1), "claim " + id)
			var row := expected.sigils[id]
			row.stones = row.stones.add(BigDecimal.parse(rewards[i]))
			row.claimed += 1
			_check.call(not game.apply_claim(id, i + 1) and
				LinhAnSave.encode(_config, "real", game.state, 0) ==
				LinhAnSave.encode(_config, "real", expected, 0), "one award only " + id)
	_check.call(game.quote_claim() == null, "finished all 54")
	return true


func _thresholds() -> bool:
	for mode: int in [100, LinhAnState.BUY_MAX]:
		var game := LinhAnGame.new(_config)
		var row := game.state.sigils.kim
		game.state.essence = BigDecimal.parse("1000000000000")
		row.level = 9
		_check.call(not game.quote_claim().can_apply and not game.apply_claim("kim", 1),
			"one level short")
		_check.call(game.apply_upgrade("kim", mode) and row.level == 50 and row.claimed == 0,
			"bulk crosses three milestones, no auto-claim")
		_check.call(not game.apply_claim("kim", 2) and not game.apply_claim("moc", 1),
			"no skip or wrong sigil")
		for i in 3:
			_check.call(game.apply_claim("kim", i + 1), "bulk claim in order")
		_check.call(row.stones.serialize() == "710" and not game.apply_claim("kim", 4),
			"ascension required")
		row.stones = row.ascension_stones()
		_check.call(game.apply_ascension("kim") and game.apply_claim("kim", 4)
			and row.stones.serialize() == "1000", "first ascension earned")
		for level: int in [75, 100]:
			row.level = level - 1
			_check.call(not game.apply_claim("kim", row.claimed + 1), "below level " + str(level))
			_check.call(game.apply_upgrade("kim", 1) and game.apply_claim("kim", row.claimed + 1),
				"at level " + str(level))
			if level == 75:
				row.stones = row.ascension_stones()
				_check.call(game.apply_ascension("kim"), "raise cap")
	return true


func _priority() -> bool:
	var game := LinhAnGame.new(_config)
	var kim := game.state.sigils.kim
	var moc := game.state.sigils.moc
	kim.level = 4
	moc.level = 10
	moc.claimed = 1
	_check.call(game.quote_claim().sigil_id == "kim", "4/10 tied with 10/25")
	moc.level = 24
	_check.call(game.staged_copy().quote_claim().sigil_id == "kim", "stay on displayed despite 24/25")
	var fresh := LinhAnGame.new(_config)
	fresh.state = game.state.snapshot(_config)
	_check.call(fresh.quote_claim().sigil_id == "moc", "fresh target picks highest ratio")
	moc.level = 25
	_check.call(game.quote_claim().sigil_id == "moc", "pending overrides displayed")
	kim.level = 10
	_check.call(not game.apply_claim("moc", 2) and game.quote_claim().sigil_id == "kim",
		"earlier pending preempts stale offer")
	_check.call(game.apply_claim("kim", 1) and game.apply_claim("moc", 2)
		and game.quote_claim().sigil_id == "moc", "reselect after claim")
	return true


func _ascension_progress() -> bool:
	var game := LinhAnGame.new(_config)
	var row := game.state.sigils.kim
	row.level = 50
	row.claimed = 3
	var cost := game.quote_ascension("kim").cost
	game.state.essence = cost.multiply(BigDecimal.parse("0.5"))
	row.stones = BigDecimal.parse("500")
	var quote := game.quote_claim()
	_check.call(quote.progress.serialize() == "500" and quote.goal.serialize() == "2000",
		"stones limit progress")
	row.stones = BigDecimal.parse("1500")
	quote = game.quote_claim()
	_check.call(quote.progress.compare(game.state.essence) == 0 and quote.goal.compare(cost) == 0,
		"essence limits progress")
	quote.progress._digits[0] = 9
	_check.call(game.state.essence.compare(cost.multiply(BigDecimal.parse("0.5"))) == 0,
		"claim preview detached from wallet")
	game.state.essence = cost.add(cost)
	row.stones = BigDecimal.parse("9999999999999999999999")
	quote = game.quote_claim()
	_check.call(quote.progress.compare(quote.goal) == 0 and not quote.can_apply
		and not game.apply_claim("kim", 4), "fully funded is not ascended")
	return true
