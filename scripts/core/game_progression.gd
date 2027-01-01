class_name GameProgression
extends RefCounted

var ascension: AscensionHandler
var rebirth: RebirthHandler
var awakening: AwakeningHandler
var cycle: CycleRebirth
var shop := SoulShopHandler.new()
var _pricing: RuneUpgradePricing
var _catalog: ConfigCatalog


func _init(catalog: ConfigCatalog, pricing: RuneUpgradePricing) -> void:
	_catalog = catalog
	_pricing = pricing
	ascension = AscensionHandler.new(pricing.level_cap)
	rebirth = RebirthHandler.new(catalog.rebirth)
	if catalog.awakening_enabled:
		awakening = AwakeningHandler.new(catalog.awakening)
		cycle = CycleRebirth.new(catalog.cycle_gates)


func preview_ascension(state: GameState, runtime: GameRuntime, id: String) -> AscensionHandler.Preview:
	var rune: RuneState = state.runes.get(id)
	if rune == null:
		return AscensionHandler.Preview.new(ProgressionResult.Code.UNKNOWN_RUNE, "Unknown Rune.")
	var production := runtime.production(id)
	var effects := runtime.soul_bonuses()
	var links := runtime.resonance_bonuses()
	var talents := runtime.talent_bonuses(links)
	return ascension.preview(
		rune.unlocked, rune.level, rune.ascension, _catalog.ascension.rank_cap(state.breakthroughs),
		func(level: int, count: int) -> float:
			return production.speed(level, runtime.speed_factor(id, effects, links, talents), count),
		func(level: int, count: int) -> BigNumber:
			var gain := runtime.gain_factor(id, count, effects, links, talents)
			return production.power(level, count, gain)
	)


func ascension_comparison(state: GameState, id: String, quote: AscensionHandler.Preview, cost_factor: float) -> Dictionary:
	var rune: RuneState = state.runes.get(id) if state != null else null
	var before := rune.snapshot() if rune != null else {}
	var view := {"error_code": quote.error_code, "ok": quote.ok, "before": before, "after": {}}
	if quote.ok:
		var after := stage_ascension(state, id, quote).runes[id].snapshot()
		var base := _catalog.rune(id).base_upgrade_cost
		var factor := BigNumber.from_factor(cost_factor)
		var cost := _pricing.first_cost(base, rune.level, rune.ascension).mul(factor)
		var next := _pricing.first_cost(base, 1, quote.next_ascension).mul(factor)
		before.merge({"cap": quote.current_level_cap, "speed": quote.speed_before,
			"power": quote.power_before.serialize(), "cost": cost.serialize()}, true)
		after.merge({"cap": quote.next_level_cap, "speed": quote.speed_after,
			"power": quote.power_after.serialize(), "cost": next.serialize()}, true)
		view["after"] = after
	return view


func stage_ascension(state: GameState, id: String, quote: AscensionHandler.Preview) -> GameState:
	var staged := state.progression_copy()
	var rune := state.runes[id]
	staged.runes[id] = rune.reset_progress(rune.unlocked, quote.next_ascension)
	return staged


func preview_rebirth(state: GameState, runtime: GameRuntime) -> RebirthQuote:
	var links := runtime.resonance_bonuses()
	if cycle == null:
		return rebirth.preview(state.economy.essence, state.economy.soul_shards, state.rebirth_count, links.soul_reward)
	var source := CycleRebirth.Inputs.new()
	source.ts = state.awakening.ts
	source.breakthroughs = state.breakthroughs
	source.revision = state.awakening.revision
	source.lifetime = state.rebirth_count
	source.balance = state.economy.soul_shards
	source.essence = state.economy.essence
	source.blood_rank = state.runes.blood.ascension if state.runes.blood.unlocked else 0
	source.rune_count = _catalog.rune_ids().size()
	for rune: RuneState in state.runes.values():
		if rune.unlocked:
			source.ascensions.append(rune.ascension)
	source.default_count = _catalog.awakening.defaults.size()
	for id: String in _catalog.awakening.defaults:
		if id in links.active:
			source.defaults_active += 1
	source.form_active = not links.form.is_empty()
	source.pair_reward = links.soul_reward
	source.talent_reward = runtime.talent_bonuses(links).soul
	source.array_reward = _catalog.breakthrough.factor(state.breakthroughs, "soul")
	return cycle.preview(source)


func preview_breakthrough(state: GameState) -> BreakthroughQuote:
	var quote := _catalog.breakthrough.preview(state.awakening.ts, state.economy.essence,
		state.breakthroughs, state.dark_matter, state.awakening.revision, state.secret_seals,
		_catalog.dark_hall.reward_bonus(state.dark_hall_levels))
	if not quote.converged:
		var kept := _catalog.talents.retained(state.awakening.ts if quote.is_final else 0,
			state.breakthroughs + 1, state.talents)
		quote.talents_lost = state.talents.slice(kept.size())
		_add_stage_gates(quote.after, state.breakthroughs + 1)
	_add_stage_gates(quote.now, state.breakthroughs)
	return quote


func _add_stage_gates(values: Dictionary, count: int) -> void:
	values["rank_cap"] = _catalog.ascension.rank_cap(count)
	values["rebirth_threshold"] = _catalog.cycle_gates.next(0, count).threshold.serialize()


func stage_breakthrough(state: GameState, quote: BreakthroughQuote) -> GameState:
	var staged := state.progression_copy() if quote.is_final else _restart_runes(state)
	if quote.is_final:
		staged.secret_seals += quote.seal_gift
	else:
		staged.economy.soul_shards = BigNumber.new()
		staged.soul_upgrades.clear()
		staged.awakening.reset_lower_cycle(staged.resonance_links)
	staged.breakthroughs += 1
	staged.talents = _catalog.talents.retained(staged.awakening.ts, staged.breakthroughs, staged.talents)
	staged.dark_matter += quote.reward
	return staged


func preview_purification(state: GameState, id: String) -> PurificationQuote:
	return _catalog.purification.preview(state.purification, state.breakthroughs > 0, id,
		state.dark_matter, state.awakening.revision, _catalog.dark_hall.discount_tenths(state.dark_hall_levels))


func preview_dark_hall(state: GameState, id: String) -> DarkHallQuote:
	return _catalog.dark_hall.preview(state.dark_hall_levels, state.breakthroughs, id,
		state.dark_matter, state.awakening.revision)


func prepare_matter_purchase(state: GameState, expected: MatterPurchaseQuote) -> Dictionary:
	if expected == null or not (expected is PurificationQuote or expected is DarkHallQuote):
		return {"result": ProgressionResult.new(ProgressionResult.Code.STALE_QUOTE), "state": null}
	var live: MatterPurchaseQuote = preview_dark_hall(state, expected.item_id) if expected is DarkHallQuote \
		else preview_purification(state, expected.item_id)
	if not live.ok and not expected.ok:
		return {"result": live, "state": null}
	if not live.matches(expected):
		return {"result": ProgressionResult.new(ProgressionResult.Code.STALE_QUOTE), "state": null}
	var staged := _stage_dark_hall(state, live) if live is DarkHallQuote else stage_purification(state, live)
	return {"result": live if staged != null else ProgressionResult.new(ProgressionResult.Code.NUMERIC_LIMIT),
		"state": staged}


func _stage_dark_hall(state: GameState, quote: DarkHallQuote) -> GameState:
	var staged := state.progression_copy()
	staged.dark_matter -= quote.cost
	staged.dark_hall_levels[quote.item_id] = quote.level + 1
	return staged


func stage_purification(state: GameState, quote: PurificationQuote) -> GameState:
	var next := _catalog.purification.after_purchase(state.purification, quote.tier_id)
	if next == null:
		return null
	var staged := state.progression_copy()
	staged.dark_matter -= quote.cost
	staged.purification = next
	return staged


func _restart_runes(state: GameState) -> GameState:
	var staged := state.progression_copy()
	for id: String in state.runes:
		var initial := RuneState.initial(_catalog.rune(id))
		initial.mastery = state.runes[id].mastery
		initial.mastery_lifetime = state.runes[id].mastery_lifetime
		staged.runes[id] = initial
	staged.economy.essence = BigNumber.new()
	return staged


func stage_rebirth(state: GameState, quote: RebirthQuote) -> GameState:
	var staged := _restart_runes(state)
	staged.economy.soul_shards = quote.balance_after
	staged.rebirth_count += 1
	if staged.awakening != null:
		staged.awakening.ts += 1
	return staged


func stage_awakening(state: GameState, quote: AwakeningQuote) -> GameState:
	var staged := state.progression_copy()
	awakening.grant(staged.awakening, quote)
	staged.economy.soul_shards = quote.balance_after
	return staged


func stage_talent(state: GameState, quote: TalentQuote) -> GameState:
	var staged := state.progression_copy()
	if quote.action == TalentSystem.RESPEC:
		staged.talents.clear()
	else:
		staged.talents.append(quote.id)
	return staged


func stage_purchase(state: GameState, id: String, quote: SoulShopHandler.Preview) -> GameState:
	var staged := state.progression_copy()
	staged.economy.soul_shards = quote.balance_after
	staged.soul_upgrades[id] = quote.next_level
	return staged
