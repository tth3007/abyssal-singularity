class_name LinhAnFixtureTests
extends RefCounted

const Ref := preload("res://tests/linh_an/reference.gd")


static func run(check: Callable) -> bool:
	var config := LinhAnConfigLoader.load_file().config
	var game := LinhAnGame.new(config)
	for definition in config.sigils:
		game.state.sigils[definition.id].level = 1
	return _production(game, check) and _prices(game, check) and _conversions(config, check)


static func _production(game: LinhAnGame, check: Callable) -> bool:
	var kim := game.state.sigils["kim"]
	for key: String in Ref.OUTPUT_PER_CYCLE:
		kim.level = int(key)
		kim.ascensions = 0
		while kim.level > kim.cap():
			kim.ascensions += 1
		check.call(kim.output() == Ref.OUTPUT_PER_CYCLE[key], "output L" + key)
	# Reuse timing vectors only as elapsed online ms. No wall clock or offline credit.
	for sample: Dictionary in Ref.OFFLINE:
		# Original vectors describe normal speed. Focus another open sigil.
		game.state.focused_id = "moc" if sample.an == "kim" else "kim"
		var row := game.state.sigils[sample.an]
		row.level = sample.level
		row.ascensions = 0
		row.stones = BigDecimal.new()
		row.phase_units = sample.phase_s * 2000
		var changed := game.advance_ms(sample.elapsed_s * 1000)
		check.call(changed == (sample.elapsed_s > 0) and row.phase_units == sample.phase_after_s * 2000 \
			and row.stones.serialize() == str(sample.stones) and sample.cycles * row.output() == sample.stones,
			"online " + str(sample))
	return true


static func _prices(game: LinhAnGame, check: Callable) -> bool:
	var twice := BigDecimal.parse("2")
	for id: String in Ref.LEVEL_PRICE:
		var row := game.state.sigils[id]
		for key: String in Ref.LEVEL_PRICE[id]:
			row.level = int(key)
			row.ascensions = 0
			while row.level >= row.cap():
				row.ascensions += 1
			var quote := game.quote_upgrade(id, 1)
			check.call(quote.cost.serialize() == Ref.LEVEL_PRICE[id][key], id + " P(" + key + ")")
		for a in 11:
			row.ascensions = a
			row.level = 50 + 25 * a
			var rate := game.quote_exchange(id).rates[id]
			check.call(rate.multiply(twice).serialize() == str(Ref.RATE_X2[id][a]), "%s rate %d" % [id, a])
			if a == 10:
				continue
			var asc := game.quote_ascension(id)
			check.call(asc.stones[id].serialize() == Ref.ASCENSION_STONES[a], "%s stones %d" % [id, a])
			check.call(asc.cost.serialize() == Ref.ASCENSION_ESSENCE[id][a], "%s essence %d" % [id, a])
	for sample: Array in [
		["kim", 1, 10, "kim L1 +10"], ["kim", 1, 100, "kim L1 +49"],
		["hoa", 1, 10, "hoa L1 +10"], ["kim", 45, 10, "kim L45 x10 (chi con 5 cap)"]
	]:
		var row := game.state.sigils[sample[0]]
		row.level = sample[1]
		row.ascensions = 0
		var quote := game.quote_upgrade(sample[0], sample[2])
		check.call(quote.cost.serialize() == Ref.BULK_PRICE[sample[3]], sample[3])
	return true


static func _conversions(config: LinhAnConfig, check: Callable) -> bool:
	for sample: Dictionary in Ref.CONVERT:
		var game := LinhAnGame.new(config)
		# Four open => reserve for Thổ, optionally also reserve Kim's first ascension.
		for i in 4:
			game.state.sigils[config.sigils[i].id].level = 1
		var row := game.state.sigils["kim"]
		row.level = 50 if sample.keep == 2100 else 1
		row.stones = BigDecimal.parse(str(sample.balance))
		game.set_keep(sample.keep > 0)
		game.set_percent(sample.percent)
		var quote := game.quote_exchange("kim")
		check.call(quote.reserves["kim"].serialize() == str(sample.keep) \
			and quote.stones["kim"].serialize() == str(sample.converted) \
			and quote.can_apply == (sample.converted > 0), "convert " + str(sample))
		check.call(game.apply_exchange("kim") == quote.can_apply \
			and row.stones.serialize() == str(sample.balance - sample.converted) \
			and game.state.essence.serialize() == str(10 + sample.converted), "apply " + str(sample))
	return true
