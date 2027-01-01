class_name GameBootstrap
extends RefCounted

# The cycle rules and MVP2 persistence ship together with the gate and quote UI.
const ENABLE_AWAKENING := true

static var save_directory := SaveService.QA if qa_enabled() else SaveService.REAL


static func start(manager: GameManagerNode) -> void:
	if manager.is_started():
		return
	var service := ConfigService.new()
	var catalog := service.load_catalog("res://data", ENABLE_AWAKENING)
	if catalog == null:
		for error: String in service.errors():
			push_error(error)
		return
	var status := start_from_storage(manager, catalog, save_directory)
	if not manager.is_started():
		push_error("Save load blocked: " + SaveResult.Code.keys()[status])
	elif status in [SaveResult.Code.RECOVERED_BACKUP, SaveResult.Code.RECOVERED_TEMP]:
		push_warning("Save recovery: " + SaveResult.Code.keys()[status])


static func start_from_storage(
		manager: GameManagerNode, catalog: ConfigCatalog, directory: String,
		utc_now: Callable = Callable(), claim_elapsed := true
) -> SaveResult.Code:
	if manager.is_started():
		return SaveResult.Code.UNAVAILABLE
	if not SaveService.safe_directory(directory) or DirAccess.make_dir_recursive_absolute(directory) != OK:
		return SaveResult.Code.IO_ERROR
	var pricing := create_pricing(catalog)
	var saves := SaveService.new(SaveCodec.new(catalog, pricing), directory)
	var loaded := saves.load_game()
	if loaded.code == SaveResult.Code.EMPTY:
		loaded.state = create_state(catalog)
	if loaded.state == null:
		return loaded.code
	var runtime := create_runtime(catalog, loaded.state, loaded.remainder)
	var clock := OfflineClock.new(catalog.offline, loaded.saved_at_unix, utc_now)
	# A fresh game has no absence to claim, even if the clock ticks while it starts.
	var claim := claim_elapsed and loaded.code != SaveResult.Code.EMPTY
	if not claim:
		clock.checkpoint = clock.now()
	if loaded.code == SaveResult.Code.EMPTY:
		var status := saves.save_game(loaded.state, clock.checkpoint, loaded.remainder)
		if status != SaveResult.Code.SAVED:
			return status
	manager.start(
		runtime, loaded.state, catalog, RunePurchaseHandler.new(pricing), saves, clock,
		GameProgression.new(catalog, pricing), claim
	)
	return loaded.code


static func start_with_catalog(
		manager: GameManagerNode, catalog: ConfigCatalog, state: GameState
) -> void:
	var pricing := create_pricing(catalog)
	manager.start(
		create_runtime(catalog, state), state, catalog, RunePurchaseHandler.new(pricing), null, null,
		GameProgression.new(catalog, pricing)
	)


static func create_pricing(catalog: ConfigCatalog) -> RuneUpgradePricing:
	var ascension := catalog.ascension
	return RuneUpgradePricing.new(
		catalog.economy.cost_growth, ascension.max_level, ascension.ascension_level_bonus,
		ascension.ascension_cost_factor
	)


static func create_state(catalog: ConfigCatalog) -> GameState:
	var runes: Dictionary[String, RuneState] = {}
	var ids := catalog.rune_ids()
	ids.sort()
	for id: String in ids:
		runes[id] = RuneState.initial(catalog.rune(id))
	var state := GameState.new(EconomyState.new(), runes)
	if catalog.awakening_enabled:
		state.awakening = AwakeningState.new(catalog.awakening)
	return state


static func create_runtime(
		catalog: ConfigCatalog, state: GameState = null, remainder: float = 0.0
) -> GameRuntime:
	var economy := catalog.economy
	var steps := RuneSteps.new(catalog.ascension.max_level, catalog.ascension.ascension_level_bonus)
	var production: Dictionary[String, RuneProductionSystem] = {}
	for id: String in catalog.rune_ids():
		production[id] = RuneProductionSystem.new(
			catalog.rune(id), economy.speed_per_level, economy.power_growth,
			catalog.ascension.ascension_gain_factor, steps
		)
	var initial := state if state != null else create_state(catalog)
	return GameRuntime.new(
		initial, GameClock.new(catalog.game.tick_seconds, remainder), EconomyIncomeSystem.new(economy),
		production, SoulUpgradeEffects.new(catalog.upgrades()),
		ResonanceHandler.new(catalog.resonance_pairs(), catalog.max_resonance_links, catalog.awakening if catalog.awakening_enabled else null),
		catalog.talents, catalog.mastery_milestones(), catalog.breakthrough,
		catalog.purification if catalog.awakening_enabled else null, catalog.dark_hall
	)


static func rune_visuals(catalog: Dictionary) -> Dictionary:
	var repository := RuneVisualRepository.new()
	var visuals := {}
	for rune: Dictionary in catalog.get("runes", []):
		var visual := repository.lookup(rune.id, rune.visual_id)
		visuals[rune.id] = {
			"icon": visual.icon if visual != null else null,
			"color": visual.primary_color if visual != null else Color.WHITE,
		}
	return visuals


static func qa_enabled() -> bool:
	return SaveService.qa_enabled()
