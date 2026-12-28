class_name GameBootstrap
extends RefCounted


static func start(manager: GameManagerNode) -> void:
	if manager.is_started():
		return
	var service := ConfigService.new()
	var catalog := service.load_catalog()
	if catalog == null:
		for error: String in service.errors():
			push_error(error)
		return
	start_with_catalog(manager, catalog, create_state(catalog))


static func start_with_catalog(
		manager: GameManagerNode, catalog: ConfigCatalog, state: GameState
) -> void:
	var ascension := catalog.ascension
	var pricing := RuneUpgradePricing.new(
		catalog.economy.cost_growth, ascension.max_level, ascension.ascension_level_bonus,
		ascension.ascension_cost_factor
	)
	manager.start(create_runtime(catalog, state), state, catalog, RunePurchaseHandler.new(pricing))


static func create_state(catalog: ConfigCatalog) -> GameState:
	var runes: Dictionary[String, RuneState] = {}
	var ids := catalog.rune_ids()
	ids.sort()
	for id: String in ids:
		var rune := RuneState.new(catalog.rune(id).base_power)
		rune.unlocked = id == "blood"
		runes[id] = rune
	return GameState.new(EconomyState.new(), runes)


static func create_runtime(catalog: ConfigCatalog, state: GameState = null) -> GameRuntime:
	var economy := catalog.economy
	var production: Dictionary[String, RuneProductionSystem] = {}
	for id: String in catalog.rune_ids():
		production[id] = RuneProductionSystem.new(
			catalog.rune(id), economy.speed_per_level, economy.base_power_gain,
			catalog.ascension.ascension_gain_factor
		)
	var initial := state if state != null else create_state(catalog)
	return GameRuntime.new(
		initial, GameClock.new(catalog.game.tick_seconds), EconomyIncomeSystem.new(economy),
		production
	)
