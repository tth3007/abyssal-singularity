class_name LinhAnUIFixture
extends RefCounted

## In-memory domain fixture, not a game composition root and never reads saves.
var config: LinhAnConfig
var game: LinhAnGame
var mode := 1
var quote_calls := 0
var intents := 0


func _init() -> void:
	var result := LinhAnConfigLoader.load_file()
	assert(result.config != null)
	config = result.config
	game = LinhAnGame.new(config)


func adapter() -> LinhAnUIAdapter:
	return LinhAnUIAdapter.new(config, snapshot, quote, dispatch)


func snapshot() -> LinhAnState:
	game.state.buy_mode = mode
	return game.state



func quote(action: String, id: String, selection: int) -> LinhAnQuote:
	quote_calls += 1
	match action:
		"upgrade": return game.quote_upgrade(id, selection)
		"ascend": return game.quote_ascension(id)
		"unlock": return game.quote_unlock(id)
		"claim": return game.quote_claim()
		"exchange": return game.quote_exchange(id)
		"exchange_all": return game.quote_exchange_all()
	return null


func dispatch(action: String, id: String, selection: int) -> bool:
	intents += 1
	match action:
		"upgrade": return game.apply_upgrade(id, selection)
		"ascend": return game.apply_ascension(id)
		"unlock": return game.apply_unlock(id, selection)
		"claim": return game.apply_claim(id, selection)
		"exchange": return game.apply_exchange(id)
		"exchange_all": return game.apply_exchange_all()
		"percent": return game.set_percent(selection)
		"keep": return game.set_keep(bool(selection))
		"focus": return game.set_focus(id)
		"mode":
			if selection in LinhAnState.BUY_MODES:
				mode = selection
				return true
	return false


func sample() -> void:
	## Approved concept-like, but all live values/prices sourced from R3.
	game.state.essence = BigDecimal.parse("3420")
	var levels := [68, 50, 27, 6]
	var amounts := ["1240", "860", "412", "96"]
	var phases := [6000, 8800, 22200, 9200]
	for i in range(4):
		var row := game.state.sigils[config.sigils[i].id]
		row.level = levels[i]
		row.ascensions = 1 if i == 0 else 0
		row.stones = BigDecimal.parse(amounts[i])
		row.phase_units = phases[i] * 2
	assert(game.state.is_valid(config))


func large() -> void:
	game.state.essence = BigDecimal.parse("1234567890123456789012345678901234567890123456.5")
	for item in config.sigils:
		var row := game.state.sigils[item.id]
		row.level = 300
		row.ascensions = 10
		row.stones = BigDecimal.parse("99999999999999999999999999999999999")
		row.phase_units = item.cycle_seconds * 1000
	assert(game.state.is_valid(config))
