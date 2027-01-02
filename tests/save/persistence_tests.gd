class_name PersistenceTests
extends SaveFixture


func run(assertion: Callable) -> bool:
	check = assertion
	return _fresh() and _economic() and _high_level() and cleanup()


func _fresh() -> bool:
	var game := session()
	check.call(game.start() and encode(committed().state) == encode(player()), "fresh initial save")
	var detached := game.snapshot()
	detached.sigils.kim.level = 50
	detached.essence._digits[0] = 9
	check.call(encode(game.snapshot()) == encode(player()), "no snapshot aliases")
	var before := bytes()
	# Seal 1 now fits the starting wallet. Seal 2 is premature and claims are unearned.
	check.call(not game.unlock("moc", 2) and not game.claim("kim", 1) and bytes() == before,
		"fresh session rejects wrong seal and unearned milestone")
	check.call(not game.upgrade("moc") and not game.unlock("thuy", 1) and not game.exchange_all() \
		and not game.ascend("kim") and not game.set_buy_mode(2) and bytes() == before, "reject no-op")
	check.call(game.set_percent(25) and game.set_keep(false) and game.set_buy_mode(10), "preferences")
	var reload := session()
	if not reload.start():
		return false
	var state := reload.snapshot()
	check.call(not state.keep and state.percent == 25 and state.buy_mode == 10, "preferences persist")
	before = bytes()
	check.call(not reload.upgrade("kim") and bytes() == before, "purchase uses saved mode")
	clock.ticks += 10000
	clock.wall += 10000
	check.call(reload.set_buy_mode(1) and reload.upgrade("kim"), "buy")
	state = committed().state
	check.call(state.essence.serialize() == "5" and state.sigils.kim.level == 2 \
		and state.sigils.kim.stones.serialize() == "1", "purchase durable with prior production")
	return true


func _economic() -> bool:
	var initial := player()
	initial.essence = BigDecimal.parse("1000000000000000000000000.5")
	initial.sigils.kim.level = 50
	initial.sigils.kim.phase_units = 234
	initial.sigils.kim.stones = BigDecimal.parse("1999")
	initial.sigils.moc.level = 1
	initial.broken_seals = 2 # Only seal 3 requires each prior stone (§1.10).
	initial.sigils.moc.stones = BigDecimal.parse("29")
	if not seed_save(initial):
		return false
	var game := session()
	if not game.start():
		return false
	var before := bytes()
	check.call(not game.ascend("kim") and not game.unlock("thuy", 3) and bytes() == before,
		"one stone short, no partial debit")
	initial.sigils.kim.stones = BigDecimal.parse("2081")
	initial.sigils.moc.stones = BigDecimal.parse("80")
	if not seed_save(initial):
		return false
	game = session()
	if not game.start():
		return false
	var expected := LinhAnGame.new(config)
	expected.state = initial
	check.call(game.ascend("kim") and expected.apply_ascension("kim") \
		and encode(committed().state) == encode(expected.state), "durable ascension")
	check.call(game.unlock("thuy", 3) and expected.apply_unlock("thuy", 3) \
		and encode(committed().state) == encode(expected.state), "durable unlock")
	if not game.set_keep(false) or not expected.set_keep(false):
		return false
	before = bytes()
	store.fault = LinhAnStore.PRIMARY
	check.call(not game.exchange_all() and not game.error.is_empty() and bytes() == before \
		and encode(game.snapshot()) == encode(expected.state), "exchange interrupted before commit")
	store.fault = ""
	game = session()
	check.call(game.start() and encode(game.snapshot()) == encode(expected.state), "restart before")
	check.call(game.exchange("kim") and expected.apply_exchange("kim") \
		and encode(committed().state) == encode(expected.state), "durable exchange")
	check.call(game.exchange_all() and expected.apply_exchange_all(), "exchange all")
	game = session()
	check.call(game.start() and encode(game.snapshot()) == encode(expected.state), "restart after")
	return true


func _high_level() -> bool:
	var initial := player()
	for id in initial.sigils:
		initial.sigils[id].level = 275
		initial.sigils[id].ascensions = 10
	if not seed_save(initial):
		return false
	var game := session()
	if not game.start():
		return false
	for id in initial.sigils:
		var prices := game._game._prices[id]
		check.call(prices._prefix.size() == 300, "prewarmed " + id)
		game._game.quote_upgrade(id, LinhAnState.BUY_MAX)
	return true
