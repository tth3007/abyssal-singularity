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
	manager.start(create_runtime(catalog))


static func create_runtime(catalog: ConfigCatalog) -> GameRuntime:
	var blood := catalog.rune("blood")
	var economy := catalog.economy
	var state := GameState.new(EconomyState.new(), blood.id, RuneState.new(blood.base_power))
	var rune_production := RuneProductionSystem.new(
		blood, economy.speed_per_level, economy.base_power_gain
	)
	return GameRuntime.new(
		state, GameClock.new(catalog.game.tick_seconds), EconomyIncomeSystem.new(economy),
		rune_production
	)
