class_name LinhAnTransactionTests
extends RefCounted

const MAX_MODE := LinhAnState.BUY_MAX

var _config := LinhAnConfigLoader.load_file().config
var _check: Callable


func run(check: Callable) -> bool:
	_check = check
	var original := _definitions()
	for suite: Callable in [_initial, _cycles, _upgrade, _unlock, _ascend, _exchange, _invalid]:
		if suite.call() != true:
			return false
	_check.call(original == _definitions(), "all shared definitions unchanged")
	return true


func _definitions() -> Array:
	var data := [_config.initial_sigil, _config.initial_essence.serialize(), _config.schema_version]
	for d in _config.sigils:
		data.append([d.id, d.name_vi, d.stone_name_vi, d.stone_short_vi, d.cycle_seconds,
			d.base_upgrade_cost.serialize(), d.unlock_essence.serialize(),
			d.unlock_stones_each_prior.serialize(), d.exchange_rate.serialize()])
	return data


func _snapshot(game: LinhAnGame) -> Array:
	var state := game.state
	var data := [state.essence.serialize(), state.percent, state.keep, state.broken_seals, state.focused_id]
	for id in state.sigils:
		var row := state.sigils[id]
		data.append([id, row.id, row.level, row.ascensions, row.phase_units, row.claimed,
			row.stones.serialize() if row.stones != null else "<null>"])
	return data


func _reject(game: LinhAnGame, action: Callable, label: String) -> void:
	var before := _snapshot(game)
	_check.call(action.call() == false and _snapshot(game) == before, "atomic rejection " + label)


func _initial() -> bool:
	var game := LinhAnGame.new(_config)
	var state := game.state
	_check.call(state.essence.serialize() == "10" and state.percent == 50 and state.keep, "defaults")
	_check.call(state.sigils.size() == 9 and state.is_valid(_config), "initial state")
	for id in state.sigils:
		var row := state.sigils[id]
		_check.call(row.level == int(id == "kim") and row.ascensions == 0 and row.phase_units == 0 \
			and row.stones.serialize() == "0", "initial " + id)
	_reject(game, game.apply_exchange_all, "empty wallet")
	_reject(game, game.apply_ascension.bind("kim"), "not at cap")
	_reject(game, game.apply_unlock.bind("kim", 1), "already unlocked")
	_reject(game, game.apply_unlock.bind("thuy", 1), "out of sequence")
	# Mộc's first seal now costs 8, within the starting 10 (§1.10).
	game.state.essence = BigDecimal.parse("7")
	for id: String in ["", "unknown", "moc"]:
		_reject(game, game.apply_upgrade.bind(id, 1), "upgrade " + id)
		_reject(game, game.apply_ascension.bind(id), "ascend " + id)
		_reject(game, game.apply_exchange.bind(id), "exchange " + id)
		_reject(game, game.apply_unlock.bind(id, 1), "unlock " + id)
	for mode: int in [-2, 0, 2, 25, 101]:
		_reject(game, game.apply_upgrade.bind("kim", mode), "buy mode " + str(mode))
	for percent: int in [-1, 0, 1, 49, 50, 101]:
		_reject(game, game.set_percent.bind(percent), "percent invalid or unchanged")
	_reject(game, game.set_keep.bind(true), "keep unchanged")
	return true


func _cycles() -> bool:
	var game := LinhAnGame.new(_config)
	var row := game.state.sigils["kim"]
	_reject(game, game.advance_ms.bind(-1), "negative elapsed")
	_reject(game, game.advance_ms.bind(0), "zero elapsed")
	game.advance_ms(6666)
	_check.call(row.phase_units == 19998 and row.stones.serialize() == "0", "no partial stones")
	_check.call(game.apply_upgrade("kim", 1) and row.phase_units == 19998, "upgrade preserves phase")
	game.advance_ms(1)
	_check.call(row.phase_units == 1 and row.stones.serialize() == "2", "level at payout")
	game.advance_ms(36000001)
	_check.call(row.phase_units == 4 and row.stones.serialize() == "10802", "online over eight hours")
	_check.call(game.state.sigils["moc"].phase_units == 0 and game.state.essence.serialize() == "5",
		"no locked production or automatic action")
	row.level = 300
	row.ascensions = 10
	row.phase_units = 19999
	row.stones = BigDecimal.new()
	game.advance_ms(9223372036854775807)
	_check.call(row.phase_units == 7420 and row.stones.serialize() == "1700051933833073049600",
		"int64 elapsed and wider payout")
	return true


func _upgrade() -> bool:
	var game := LinhAnGame.new(_config)
	var row := game.state.sigils["kim"]
	var prices := LinhAnPrices.new(_config.sigils[0])
	_check.call(prices.cost(1, 300) == null and prices.cost(0, 1) == null \
		and prices.ascension(300) == null and prices.affordable(1, 301, game.state.essence) == 0,
		"invalid price requests cannot grow the cache")
	_check.call(not LinhAnGame.can(game.quote_upgrade("moc", 1)), "null quote disabled")
	_check.call(LinhAnGame.can(game.quote_upgrade("kim", 1)), "affordable quote enabled")
	game.state.essence = BigDecimal.parse("11")
	game.apply_upgrade("kim", 1)
	_check.call(game.apply_upgrade("kim", 1) and row.level == 3 \
		and game.state.essence.serialize() == "0", "reprice after level change")
	for mode: int in [1, 10, 100]:
		row.level = 45
		game.state.essence = BigDecimal.new()
		var quote := game.quote_upgrade("kim", mode)
		_check.call(quote.levels == mini(mode, 5) and not quote.can_apply, "clamp " + str(mode))
		game.state.essence = quote.cost.subtract(BigDecimal.parse("0.5"))
		_reject(game, game.apply_upgrade.bind("kim", mode), "short by half " + str(mode))
		game.state.essence = quote.cost
		_check.call(game.apply_upgrade("kim", mode) and row.level == 45 + mini(mode, 5) \
			and row.ascensions == 0 and game.state.essence.serialize() == "0", "buy " + str(mode))
	_reject(game, game.apply_upgrade.bind("kim", MAX_MODE), "MAX at cap")
	row.level = 1
	_check.call(game.quote_upgrade("kim", MAX_MODE).levels == 0, "MAX zero")
	_reject(game, game.apply_upgrade.bind("kim", MAX_MODE), "no affordable level")
	game.state.essence = BigDecimal.parse("84")
	var stale := game.quote_upgrade("kim", 10)
	_check.call(stale.can_apply and stale.cost.serialize() == "84", "x10 initially affordable")
	game.state.essence = BigDecimal.parse("83.5")
	stale.cost = BigDecimal.new()
	_reject(game, game.apply_upgrade.bind("kim", 10), "tampered or stale preview")
	var partial := game.quote_upgrade("kim", MAX_MODE)
	_check.call(partial.levels == 9 and partial.cost.serialize() == "72", "MAX partial quote")
	_check.call(game.apply_upgrade("kim", MAX_MODE) and row.level == 10 \
		and game.state.essence.serialize() == "11.5", "MAX partial debit")
	game.state.essence = BigDecimal.parse("5309")
	game.advance_ms(20000000)
	_check.call(game.apply_upgrade("kim", MAX_MODE) and row.level == 50 and row.ascensions == 0 \
		and game.state.essence.serialize() == "72", "MAX stops at cap")
	_reject(game, game.apply_upgrade.bind("kim", 1), "cannot buy past cap")
	game.state.essence = BigDecimal.parse("100000")
	_check.call(game.advance_ms(10000) and row.ascensions == 0 and row.level == 50 \
		and game.quote_ascension("kim").can_apply, "no automatic ascension with both currencies")
	return true


func _unlock() -> bool:
	var game := LinhAnGame.new(_config)
	var costs := [
		[8, 12, 20], [60, 90, 150], [360, 540, 900], [2160, 3240, 5400],
		[12960, 19440, 32400], [77760, 116640, 194400], [466560, 699840, 1166400],
		[2799360, 4199040, 6998400]
	]
	for i in range(1, 9):
		var d := _config.sigils[i]
		var total := BigDecimal.new()
		for j in i:
			var prior := game.state.sigils[_config.sigils[j].id]
			prior.stones = BigDecimal.new()
			prior.phase_units = 123
		for seal in range(1, 4):
			var quote := game.quote_unlock(d.id)
			_check.call(quote.seal == seal and quote.cost.serialize() == str(costs[i - 1][seal - 1]),
				"contract seal price " + d.id)
			total = total.add(quote.cost)
			for delta: String in ["1", "0.5"]:
				game.state.essence = quote.cost.subtract(BigDecimal.parse(delta))
				_reject(game, game.apply_unlock.bind(d.id, seal), "missing essence " + d.id)
			game.state.essence = quote.cost
			var exchange := game.quote_exchange_all()
			for id in exchange.reserves:
				_check.call(exchange.reserves[id].compare(d.unlock_stones_each_prior) == 0,
					"reserve from first seal " + id)
			if seal < 3:
				_check.call(quote.stones.is_empty() and game.apply_unlock(d.id, seal)
					and game.state.broken_seals == seal and game.state.sigils[d.id].level == 0
					and game.state.essence.serialize() == "0", "pure essence seal " + d.id)
				game.state.essence = d.unlock_essence
				_reject(game, game.apply_unlock.bind(d.id, seal), "stale seal " + d.id)
				for id in exchange.reserves:
					_check.call(game.state.sigils[id].stones.serialize() == "0", "no stone change")
		_check.call(total.compare(d.unlock_essence) == 0, "unchanged total " + d.id)
		for j in i:
			game.state.sigils[_config.sigils[j].id].stones = d.unlock_stones_each_prior.add(BigDecimal.parse("1"))
		var quote := game.quote_unlock(d.id)
		_check.call(quote.can_apply and quote.stones.size() == i, "all prior types " + d.id)
		for id in quote.stones:
			var prior := game.state.sigils[id]
			var before := prior.stones
			prior.stones = d.unlock_stones_each_prior.subtract(BigDecimal.parse("1"))
			_reject(game, game.apply_unlock.bind(d.id, 3), "prior stone missing " + id)
			prior.stones = before
		var last := game.state.sigils[_config.sigils[i - 1].id]
		last.stones = d.unlock_stones_each_prior
		for delta: String in ["1", "0.5"]:
			game.state.essence = quote.cost.subtract(BigDecimal.parse(delta))
			_reject(game, game.apply_unlock.bind(d.id, 3), "final essence short " + d.id)
		game.state.essence = quote.cost
		var fresh := game.state.sigils[d.id]
		_check.call(game.apply_unlock(d.id, 3) and game.state.broken_seals == 0
			and game.state.essence.serialize() == "0"
			and fresh.level == 1 and fresh.ascensions == 0 and fresh.phase_units == 0 \
			and fresh.stones.serialize() == "0", "open " + d.id)
		for j in i:
			var prior := game.state.sigils[_config.sigils[j].id]
			_check.call(prior.stones.serialize() == str(int(prior != last)) and prior.phase_units == 123,
				"charge S for " + prior.id)
		_reject(game, game.apply_unlock.bind(d.id, 1), "repeat " + d.id)
	var all := game.quote_exchange_all()
	for id in game.state.sigils:
		_check.call(all.reserves[id].serialize() == "0", "no next reserve " + id)
	return true


func _ascend() -> bool:
	var game := LinhAnGame.new(_config)
	var row := game.state.sigils["kim"]
	row.phase_units = 4567
	for a in 10:
		var cap := 50 + 25 * a
		row.level = cap
		var quote := game.quote_ascension("kim")
		game.state.essence = quote.cost.subtract(BigDecimal.parse("0.5"))
		row.stones = quote.stones["kim"]
		_reject(game, game.apply_ascension.bind("kim"), "short essence A" + str(a))
		game.state.essence = quote.cost
		row.stones = row.stones.subtract(BigDecimal.parse("1"))
		_reject(game, game.apply_ascension.bind("kim"), "short stones A" + str(a))
		row.stones = quote.stones["kim"]
		_check.call(game.apply_ascension("kim") and row.level == cap and row.ascensions == a + 1 \
			and row.phase_units == 4567 and game.state.essence.serialize() == "0" \
			and row.stones.serialize() == "0", "ascend A" + str(a))
		_reject(game, game.apply_ascension.bind("kim"), "cannot ascend twice")
	row.level = 300
	row.stones = BigDecimal.parse("99999999999999999999999")
	game.state.essence = row.stones
	_check.call(game.quote_exchange("kim").reserves["kim"].serialize() == "10", "A10 only S")
	_reject(game, game.apply_ascension.bind("kim"), "A10")
	_reject(game, game.apply_upgrade.bind("kim", MAX_MODE), "L300")
	return true


func _exchange() -> bool:
	var game := LinhAnGame.new(_config)
	var kim := game.state.sigils["kim"]
	var moc := game.state.sigils["moc"]
	moc.level = 1
	kim.level = 50
	kim.stones = BigDecimal.parse("2035")
	moc.stones = BigDecimal.parse("31")
	var quote := game.quote_exchange_all()
	_check.call(quote.reserves["kim"].serialize() == "2030" and quote.reserves["moc"].serialize() == "30" \
		and quote.stones["kim"].serialize() == "2" and quote.stones["moc"].serialize() == "1" \
		and quote.gain.serialize() == "7", "combined keep and minimum one")
	_check.call(game.apply_exchange_all() and game.state.essence.serialize() == "17" \
		and kim.stones.serialize() == "2033" and moc.stones.serialize() == "30", "one snapshot")
	kim.ascensions = 1
	_check.call(game.set_percent(100) and game.state.keep, "change percentage")
	_check.call(game.apply_exchange("kim") and game.state.essence.serialize() == "3021.5" \
		and kim.stones.serialize() == "30" and moc.stones.serialize() == "30", "half essence")
	_reject(game, game.apply_exchange_all, "all reserved")
	_check.call(game.set_keep(false) and game.state.percent == 100, "keep off remembers percent")
	_check.call(game.apply_exchange_all() and game.state.essence.serialize() == "3216.5" \
		and kim.stones.serialize() == "0" and moc.stones.serialize() == "0", "clear both")
	_reject(game, game.apply_exchange_all, "no double credit")
	kim.stones = BigDecimal.parse("9".repeat(33))
	game.state.essence = BigDecimal.new()
	game.set_percent(25)
	_check.call(game.apply_exchange("kim") and kim.stones.serialize() == "750000000000000000000000000000000" \
		and game.state.essence.serialize() == "374999999999999999999999999999998.5", "exact wide floor")
	return true


func _invalid() -> bool:
	var game := LinhAnGame.new(_config)
	game.state.sigils["kim"].stones = BigDecimal.parse("12345")
	var moc := game.state.sigils["moc"]
	_reject(game, game.apply_exchange.bind(""), "empty ID is not all")
	for level: int in [-1, 51, 301]:
		moc.level = level
		_reject(game, game.apply_exchange_all, "corrupt later level")
		_reject(game, game.advance_ms.bind(10000), "corrupt production")
	moc.level = 1
	for a: int in [-1, 1, 11]:
		moc.ascensions = a
		_reject(game, game.apply_exchange_all, "corrupt ascension")
	moc.ascensions = 0
	moc.phase_units = 40000
	_reject(game, game.apply_upgrade.bind("kim", 1), "invalid phase")
	moc.phase_units = 0
	moc.stones = null
	_reject(game, game.apply_exchange_all, "missing last balance")
	moc.stones = BigDecimal.parse("0.5")
	_reject(game, game.apply_exchange_all, "fractional stone")
	moc.stones = BigDecimal.new()
	game.state.percent = 77
	_reject(game, game.apply_exchange_all, "corrupt percentage")
	game.state.percent = 50
	game.state.essence = BigDecimal.parse("1.25")
	_reject(game, game.apply_exchange_all, "corrupt essence")
	game.state.essence = BigDecimal.new()
	moc.level = 0
	game.state.sigils["thuy"].level = 1
	_reject(game, game.apply_exchange_all, "gap")
	game.state.sigils.erase("thuy")
	_reject(game, game.apply_exchange_all, "missing ID")
	return true
