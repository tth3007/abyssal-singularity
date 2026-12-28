class_name GameProgression
extends RefCounted

var ascension: AscensionHandler
var rebirth: RebirthHandler
var shop := SoulShopHandler.new()
var _catalog: ConfigCatalog


func _init(catalog: ConfigCatalog, pricing: RuneUpgradePricing) -> void:
	_catalog = catalog
	ascension = AscensionHandler.new(pricing.level_cap)
	rebirth = RebirthHandler.new(catalog.rebirth)


func preview_ascension(state: GameState, runtime: GameRuntime, id: String) -> AscensionHandler.Preview:
	var rune: RuneState = state.runes.get(id)
	if rune == null:
		return AscensionHandler.Preview.new(ProgressionResult.Code.UNKNOWN_RUNE, "Unknown Rune.")
	var production := runtime.production(id)
	var effects := runtime.soul_bonuses()
	var links := runtime.resonance_bonuses()
	return ascension.preview(
		rune.unlocked, rune.level, rune.ascension,
		production.speed.bind(effects.speed * links.speed_by_rune.get(id, 1.0)),
		production.gain_per_cycle.bind(effects.ascension_gain * links.gain_by_rune.get(id, 1.0))
	)


func stage_ascension(state: GameState, id: String, quote: AscensionHandler.Preview) -> GameState:
	var staged := state.simulation_copy()
	var rune := state.runes[id]
	staged.runes[id] = rune.reset_progress(_catalog.rune(id).base_power, rune.unlocked, quote.next_ascension)
	return staged


func stage_rebirth(state: GameState, quote: RebirthHandler.Preview) -> GameState:
	var staged := state.simulation_copy()
	for id: String in state.runes:
		var initial := RuneState.initial(_catalog.rune(id))
		initial.mastery = state.runes[id].mastery
		staged.runes[id] = initial
	staged.economy.essence = BigNumber.new()
	staged.economy.soul_shards = quote.balance_after
	staged.rebirth_count += 1
	return staged


func stage_purchase(state: GameState, id: String, quote: SoulShopHandler.Preview) -> GameState:
	var staged := state.simulation_copy()
	staged.economy.soul_shards = quote.balance_after
	staged.soul_upgrades[id] = quote.next_level
	return staged
