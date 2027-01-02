extends SaveFixture

# Independent positions in the contract's header grid.
const LINES := [[0, 1, 2], [3, 4, 5], [6, 7, 8], [0, 3, 6], [1, 4, 7],
	[2, 5, 8], [0, 4, 8], [2, 4, 6]]


func run(assertion: Callable) -> bool:
	check = assertion
	return _lines() and _economy() and _cycles() and _offline() and _focus() and cleanup()


func _level(row: LinhAnState.Sigil, level: int) -> void:
	row.level = level
	row.ascensions = 0
	while row.cap() < level:
		row.ascensions += 1


func _lines() -> bool:
	var state := player()
	for i in LINES.size():
		for index in config.sigils.size():
			_level(state.sigils[config.sigils[index].id], 300 if index in LINES[i] else 1)
		for index: int in LINES[i]:
			var lowest := state.sigils[config.sigils[index].id]
			for sample: Array in [[24, 0], [25, 1], [49, 1], [50, 2], [99, 2], [100, 3], [199, 3], [200, 4]]:
				_level(lowest, sample[0])
				check.call(state.is_valid(config) and state.total_tiers(config) == sample[1]
					and state.line_tier(LinhAnState.LINES[i], config) == sample[1],
					"line %d minimum %s at %d" % [i, lowest.id, sample[0]])
			_level(lowest, 300)
	for row: LinhAnState.Sigil in state.sigils.values():
		_level(row, 300)
	check.call(state.total_tiers(config) == 32 and state.production_bonus(config) == 160
		and state.sigils.kim.production(state.production_bonus(config)) == 3194880, "all eight lines additive")
	return true


func _economy() -> bool:
	var game := LinhAnGame.new(config)
	var state := game.state
	state.essence = BigDecimal.parse("100000")
	_level(state.sigils.kim, 52)
	_level(state.sigils.moc, 50)
	check.call(state.total_tiers(config) == 0, "locked third sigil contributes zero")
	_level(state.sigils.thuy, 49)
	var ascension := game.quote_ascension("moc")
	var exchange := game.quote_exchange("moc")
	var price := game.quote_upgrade("kim", 1).cost
	var reward := game.quote_claim().reward
	check.call(state.total_tiers(config) == 1 and game.apply_upgrade("thuy", 1)
		and state.total_tiers(config) == 2, "level change immediately changes bonus")
	var bonus := state.production_bonus(config)
	check.call(state.sigils.kim.output() == 208 and state.sigils.kim.production(bonus) == 228
		and state.sigils.moc.production(bonus) == 220, "floor once per cycle, shared bonus")
	check.call(game.advance_ms(20_000) and state.sigils.kim.stones.serialize() == "684"
		and state.sigils.moc.stones.serialize() == "220", "three focused and one ordinary cycle")
	var current := game.quote_exchange("moc")
	check.call(ascension.stones.moc.serialize() == "2000"
		and game.quote_ascension("moc").stones.moc.compare(ascension.stones.moc) == 0
		and game.quote_ascension("moc").cost.compare(ascension.cost) == 0
		and exchange.reserves.moc.serialize() == "2060" and current.reserves.moc.compare(exchange.reserves.moc) == 0
		and current.rates.moc.serialize() == "5" and current.rates.moc.compare(exchange.rates.moc) == 0
		and game.quote_upgrade("kim", 1).cost.compare(price) == 0 and reward.serialize() == "10"
		and game.quote_claim().reward.compare(reward) == 0, "bonus never changes costs, reserve, rate or reward")
	state.sigils.moc.stones = BigDecimal.parse("2060")
	state.sigils.thuy.stones = BigDecimal.parse("60")
	check.call(game.set_focus("moc") and game.advance_ms(1) and game.apply_ascension("moc")
		and game.apply_unlock("hoa", 1) and game.apply_unlock("hoa", 2) and game.apply_unlock("hoa", 3)
		and state.focused_id == "moc" and state.sigils.moc.phase_units == 3
		and state.sigils.moc.stones.serialize() == "0" and state.sigils.hoa.phase_units == 0,
		"ascension and unlock keep selection and progress, charge Q")
	return true


func _cycles() -> bool:
	var game := LinhAnGame.new(config)
	check.call(game.state.focused_id == "kim" and game.advance_ms(20_000)
		and game.state.sigils.kim.stones.serialize() == "3"
		and game.state.sigils.kim.phase_units == 0, "Kim exactly three cycles in 20s")
	for id: String in ["", "unknown", "moc"]:
		game.state.focused_id = id
		check.call(not game.state.is_valid(config) and encode(game.state).is_empty()
			and not game.advance_ms(1), "invalid state focus " + id)
	game.state.focused_id = "thoi_khong"
	for row: LinhAnState.Sigil in game.state.sigils.values():
		_level(row, 300)
		row.phase_units = config.find_sigil(row.id).cycle_units() - 1
	for elapsed: int in [20_001, 28_800_000, 9223372036854775807]:
		var batch := game.staged_copy()
		var chunks := game.staged_copy()
		var remaining := elapsed
		for delta: int in [1, 17, 123, 1, 17, 9999, 17]:
			remaining -= delta
			if not chunks.advance_ms(delta):
				return false
		check.call(batch.advance_ms(elapsed) and chunks.advance_ms(remaining)
			and encode(chunks.state) == encode(batch.state), "chunk parity including carry %d" % elapsed)
	return true


func _offline() -> bool:
	for id: String in ["kim", "thoi_khong"]:
		var initial := player()
		for row: LinhAnState.Sigil in initial.sigils.values():
			row.level = 1
		initial.focused_id = id
		for elapsed: int in [28_800_000, 28_800_001, 57_600_000]:
			if not seed_save(initial):
				return false
			clock.wall += elapsed
			var game := session()
			if not game.start():
				return false
			var receipt := game.take_offline_result()
			var online := LinhAnGame.new(config)
			online.state = initial.snapshot(config)
			online.advance_ms(1)
			online.advance_ms(17)
			online.advance_ms(28_799_982)
			check.call(receipt.elapsed_ms == 28_800_000 and receipt.stones.thoi_khong.serialize()
				== ("480" if id == "thoi_khong" else "320") and encode(committed().state) == encode(online.state),
				"eight real hours, offline equals chunked online " + id)
	return true


func _focus() -> bool:
	var initial := player()
	initial.sigils.moc.level = 1
	if not seed_save(initial):
		return false
	var main := preload("res://scenes/main.tscn").instantiate()
	main.time_source = clock
	main.save_root = directory
	main.store_override = store
	(Engine.get_main_loop() as SceneTree).root.add_child(main)
	var game: LinhAnSession = main.session
	var before := bytes()
	clock.ticks += 6667
	clock.wall += 6667
	for id: String in ["", "unknown", "thuy", "kim"]:
		check.call(not game.set_focus(id) and bytes() == before and encode(game.snapshot()) == encode(initial),
			"invalid, locked or unchanged selection " + id)
	check.call(game.set_focus("moc"), "select via live Main session")
	var saved := committed().state
	check.call(saved.focused_id == "moc" and saved.sigils.kim.stones.serialize() == "1"
		and saved.sigils.kim.phase_units == 1 and saved.sigils.moc.phase_units == 13334
		and saved.essence.serialize() == "10", "old selection until commit, free and exact")
	main.view.refresh()
	check.call(main.view._rows[1]._production.text == "+1 / 13,3 giây", "Main reflects durable focus")
	before = bytes()
	clock.ticks += 17
	clock.wall += 17
	for fault: String in ["write", "truncate", LinhAnStore.BACKUP, LinhAnStore.PRIMARY]:
		store.fault = fault
		check.call(not game.set_focus("kim") and not game.save_error.is_empty()
			and bytes() == before and game.snapshot().focused_id == "moc"
			and game.snapshot().sigils.kim.phase_units == 35 and game.snapshot().sigils.moc.phase_units == 13385,
			"failed focus retains old selection, elapsed settled once " + fault)
	# Exit with the publish fault still active, then restart from the last durable record.
	var settled := encode(game.snapshot())
	main.free()
	check.call(bytes() == before, "failed exit cannot publish a partial transaction")
	store.fault = ""
	var restart := session()
	check.call(restart.start() and encode(restart.snapshot()) == settled,
		"restart after failed selection uses saved focus")
	check.call(restart.set_focus("kim") and restart.set_focus("moc") and restart.set_focus("kim")
		and committed().state.sigils.kim.phase_units == 35 and committed().state.sigils.moc.phase_units == 13385,
		"switch back and forth without phase reset or extra progress")
	check.call(restart.suspend() and not restart.set_focus("moc")
		and committed().state.focused_id == "kim", "paused selection rejected")
	return true
