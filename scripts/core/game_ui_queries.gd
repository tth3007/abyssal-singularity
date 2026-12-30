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
	}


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
