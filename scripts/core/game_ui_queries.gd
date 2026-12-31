class_name GameUiQueries
extends RefCounted
## Detached values for display. Commands still validate against live state.


static func catalog(source: ConfigCatalog) -> Dictionary:
	var runes: Array[Dictionary] = []
	for id: String in source.rune_ids():
		var rune := source.rune(id)
		runes.append({"id": id, "name": rune.name, "visual_id": rune.visual_id})
	var pairs: Array[Dictionary] = []
	for pair: ResonancePairConfig in source.resonance_pairs():
		pairs.append({"id": pair.id, "rune_ids": pair.rune_ids, "effect": pair.effect_type, "value": pair.value})
	var milestones: Array[Dictionary] = []
	for milestone: MasteryMilestoneConfig in source.mastery_milestones():
		milestones.append(milestone.threshold.serialize())
	return {
		"runes": runes, "rebirth_threshold": source.rebirth.threshold.serialize(),
		"resonance_pairs": pairs, "max_resonance_links": source.max_resonance_links,
		"mastery_milestones": milestones, "awakening": _awakening_catalog(source.awakening),
		"talents": source.talents.catalog(),
	}


static func view(source: ConfigCatalog, state: GameState, runtime: GameRuntime,
		progression: GameProgression, purchases: RunePurchaseHandler, mode: String, section: String,
		active: bool) -> Dictionary:
	var result := runtime.snapshot()
	result["active"] = active
	# The only normal transition back below Transcendence is a completed breakthrough.
	var awakened := state.awakening != null and state.awakening.ts > 0
	result["access"] = {"awakening": awakened, "singularity": runtime.transcended() or state.breakthroughs > 0,
		"soul_shop": awakened or (state.breakthroughs == 0 and state.rebirth_count > 0)}
	result.access["eclipse"] = source.breakthrough.unlocked(state.breakthroughs, "convergence")
	result["stats"] = runtime.display_stats()
	# Shared wallet is visible across normal pages, not only the Singularity screen.
	if result.has("singularity"):
		result.singularity["rate"] = source.breakthrough.passive_rate(state.breakthroughs, state.economy.essence)
		result.singularity["converged"] = state.breakthroughs >= source.breakthrough.convergence_count
	if section in ["runes", "awakening"] and runtime.resonance != null:
		result["pair_states"] = runtime.resonance.pair_states(
			state.resonance_links, state.unlocked_rune_ids(), state.awakening)
	match section:
		"singularity":
			if state.awakening == null:
				return result
			result.singularity["milestones"] = source.breakthrough.milestones(state.breakthroughs)
			result["purification"] = source.purification.view(state.purification, state.breakthroughs > 0)
		"runes":
			result["cycle_timing"] = runtime.cycle_timing()
			result["rune_income"] = rune_income(result.stats, result.cycle_timing)
			var actions := rune_actions(source, state, purchases, mode, runtime.level_cost_factor())
			for id: String in actions:
				actions[id]["ascend_allowed"] = active and progression != null and actions[id].maxed \
					and progression.preview_ascension(state, runtime, id).ok
			result["rune_actions"] = actions
			if runtime.transcended():
				result["mastery_details"] = mastery_details(source, state, runtime)
		"awakening":
			result["formation_active"] = not runtime.resonance_bonuses().form.is_empty()
		"soul_shop":
			result["shop_actions"] = shop_actions(source, state, progression, runtime)
		"talent":
			if runtime.transcended():
				result["talent"] = talent_view(source.talents, state, runtime)
	return result


static func rune_income(stats: Dictionary, timing: Dictionary) -> Dictionary:
	# Essence generation shares the multiplicative power term; speed is additive.
	# Attribute the real total to each open Rune by its speed share, display only.
	var rates := {}
	var total := BigNumber.deserialize(stats.income)
	var speed: float = stats.speed
	if total == null or speed <= 0.0 or not is_finite(speed):
		return rates
	for id: String in timing:
		var period: float = timing[id].period
		if period > 0.0 and is_finite(period):
			var share := BigNumber.parse(str((1.0 / period) / speed))
			var rate := total.mul(share) if share != null else null
			if rate != null:
				rates[id] = rate.serialize()
	return rates


static func rebirth_comparison(state: GameState, progression: GameProgression, quote: RebirthQuote) -> Dictionary:
	var view := {"error_code": quote.error_code, "ok": quote.ok, "before": state.snapshot() if state != null else {},
		"after": {}}
	if quote.ok:
		view["after"] = progression.stage_rebirth(state, quote).snapshot()
		view["reward"] = quote.reward.serialize()
	return view


static func rune_actions(
		catalog_data: ConfigCatalog, state: GameState, purchases: RunePurchaseHandler,
		mode: String, cost_factor: float
) -> Dictionary:
	var actions := {}
	for id: String in state.runes:
		var rune := state.runes[id]
		var config := catalog_data.rune(id)
		var cap := purchases.level_cap(rune.ascension)
		var row := {"cap": cap, "count": 0}
		if rune.unlocked:
			var quote := purchases.quote_levels(
				mode, rune.level, rune.ascension, config.base_upgrade_cost, state.economy.essence, cost_factor
			)
			row["cost"] = quote.cost.serialize() if quote.cost != null else {}
			row["count"] = quote.result.levels_bought
			row["allowed"] = quote.result.ok
			row["maxed"] = quote.result.error_code == PurchaseResult.Code.LEVEL_CAP
		else:
			row["cost"] = config.unlock_cost.serialize()
			row["allowed"] = config.unlock_cost.compare(state.economy.essence) <= 0
			row["maxed"] = false
		actions[id] = row
	return actions


static func shop_actions(
		source: ConfigCatalog, state: GameState, progression: GameProgression, runtime: GameRuntime
) -> Array[Dictionary]:
	var actions: Array[Dictionary] = []
	if progression == null:
		return actions
	var current := runtime.soul_bonuses()
	for upgrade: UpgradeConfig in source.upgrades():
		var level: int = state.soul_upgrades.get(upgrade.id, 0)
		var quote := progression.shop.preview(upgrade, level, state.economy.soul_shards)
		var next := runtime.preview_soul_bonuses(upgrade.id, quote.next_level) if quote.cost != null else current
		actions.append({
			"id": upgrade.id, "level": level,
			"cap": upgrade.max_level if upgrade.has_max_level else -1,
			"next_level": quote.next_level, "effect": upgrade.effect_type,
			"before": current.get(upgrade.effect_type), "after": next.get(upgrade.effect_type),
			"cost": quote.cost.serialize() if quote.cost != null else {},
			"allowed": quote.ok, "maxed": quote.error_code == ProgressionResult.Code.LEVEL_CAP,
			"error_code": quote.error_code,
			"balance_after": quote.balance_after.serialize() if quote.balance_after != null else {},
		})
	return actions


static func _awakening_catalog(config: AwakeningConfig) -> Dictionary:
	if config == null:
		return {}
	var pairs := {}
	for id: String in config.pairs:
		var pair := config.pairs[id]
		pairs[id] = {"ts": pair.ts, "price": pair.price}
	var forms := {}
	for id: String in config.forms:
		var form := config.forms[id]
		forms[id] = {"ts": form.ts, "price": form.price, "effect": form.effect,
			"bonus": form.bonus, "slots": form.slots.duplicate()}
	return {"pairs": pairs, "forms": forms, "rank_ts": config.rank_ts,
		"rank_cap": config.rank_prices.size(), "gain_per_rank": config.gain_per_rank}


static func mastery_details(source: ConfigCatalog, state: GameState, runtime: GameRuntime) -> Dictionary:
	var result := {}
	for id: String in state.runes:
		var rune := state.runes[id]
		if rune.unlocked:
			result[id] = mastery_detail(source, rune, runtime.mastery_bonus(id))
	return result


static func mastery_for(source: ConfigCatalog, state: GameState, runtime: GameRuntime, id: String) -> Dictionary:
	var rune: RuneState = state.runes.get(id)
	if not runtime.transcended() or rune == null or not rune.unlocked:
		return {}
	return mastery_detail(source, rune, runtime.mastery_bonus(id))


static func mastery_detail(source: ConfigCatalog, rune: RuneState, bonus: float) -> Dictionary:
	var rows: Array[Dictionary] = []
	var next: Dictionary = {}
	var progress := 1.0
	var tier := ""
	for milestone: MasteryMilestoneConfig in source.mastery_milestones():
		var reached := rune.mastery.compare(milestone.threshold) >= 0
		var row := {"id": milestone.id, "threshold": milestone.threshold.serialize(), "bonus": milestone.bonus,
			"status": "reached" if reached else "locked"}
		if reached:
			tier = milestone.id
		if not reached and next.is_empty():
			next = row.threshold
			row.status = "next"
			progress = pow(10.0, rune.mastery.log10() - milestone.threshold.log10())
		rows.append(row)
	return {"total": rune.mastery.serialize(), "bonus": bonus, "tier": tier,
		"next": next, "fraction": progress, "milestones": rows}


static func talent_view(system: TalentSystem, state: GameState, runtime: GameRuntime) -> Dictionary:
	var ts := state.awakening.ts
	var budget := system.budget(ts)
	var links := runtime.resonance_bonuses()
	var current := runtime.talent_bonuses(links)
	var nodes: Dictionary = system.catalog().nodes
	var open_count := state.unlocked_rune_ids().size()
	var comparisons := {}
	for id: String in nodes:
		var build := state.talents.duplicate()
		if id not in build:
			build.append(id)
		var after := system.effects(ts, build, open_count, links.active.size())
		comparisons[id] = [_talent_stat(nodes[id], current),
			_talent_stat(nodes[id], after)]
	return {"budget": budget, "available": budget - state.talents.size(),
		"owned": state.talents.duplicate(), "comparisons": comparisons}


static func _talent_stat(node: Dictionary, effects: TalentSystem.Effects) -> float:
	match node.branch:
		"destruction": return effects.gain_for(node.condition)
		"chronomancer": return effects.speed_for(node.condition)
		"necromancer": return effects.soul
		"architect": return effects.exponent
	return 0.0
