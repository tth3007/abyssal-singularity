class_name GamePhantomActions
extends RefCounted
## Detached plans use the same domain handlers and fresh quotes as manual actions.

var _catalog: ConfigCatalog
var _progression: GameProgression
var _purchases: RunePurchaseHandler


func _init(catalog: ConfigCatalog, progression: GameProgression, purchases: RunePurchaseHandler) -> void:
	_catalog = catalog
	_progression = progression
	_purchases = purchases


func plan(state: GameState, runtime: GameRuntime, id: String) -> GameState:
	if state.revision_full():
		return null
	match id:
		"rune": return _rune(state, runtime)
		"ascension": return _ascension(state, runtime)
		"rebirth": return _rebirth(state, runtime)
		"soul_shop": return _soul(state)
		"talent": return _talent(state)
	return null


func eligible_rebirth(state: GameState, runtime: GameRuntime) -> bool:
	if "rebirth" not in state.phantoms.enabled or state.phantoms.minimum_reward.compare(BigNumber.new()) <= 0:
		return false
	var quote := _progression.preview_rebirth(state, runtime)
	return quote.ok and quote.reward.compare(state.phantoms.minimum_reward) >= 0


func _rune(state: GameState, runtime: GameRuntime) -> GameState:
	# First try an affordable new Rune, then level upgrades in canonical order.
	var ids := _catalog.rune_ids()
	for id: String in ids:
		var config := _catalog.rune(id)
		if state.runes[id].unlocked or not GameRunePurchases.unlock_allowed(id, ids, state.runes) \
				or state.economy.essence.compare(config.unlock_cost) < 0:
			continue
		var staged := _rune_copy(state, id)
		if GameRunePurchases.unlock(config, ids, staged.runes, staged.economy).ok:
			return staged
	for id: String in ids:
		if not state.runes[id].unlocked:
			continue
		var staged := _rune_copy(state, id)
		if GameRunePurchases.buy(staged, _catalog.rune(id), state.buy_mode, _purchases, runtime.level_cost_factor()).ok:
			return staged
	return null


func _rune_copy(state: GameState, id: String) -> GameState:
	var source := state.runes[id]
	var staged := state.progression_copy()
	var rune := source.reset_progress(source.unlocked, source.ascension)
	rune.level = source.level
	rune.phase = source.phase
	staged.runes[id] = rune
	return staged


func _ascension(state: GameState, runtime: GameRuntime) -> GameState:
	for id: String in _catalog.rune_ids():
		var quote := _progression.preview_ascension(state, runtime, id)
		if quote.ok:
			return _progression.stage_ascension(state, id, quote)
	return null


func _rebirth(state: GameState, runtime: GameRuntime) -> GameState:
	if state.phantoms.minimum_reward.compare(BigNumber.new()) <= 0:
		return null
	var quote := _progression.preview_rebirth(state, runtime)
	return _progression.stage_rebirth(state, quote) if quote.ok and \
		quote.reward.compare(state.phantoms.minimum_reward) >= 0 else null


func _soul(state: GameState) -> GameState:
	if state.awakening.ts < 1:
		return null
	var order := _prioritized(PhantomState.SHOP_PRIORITIES, state.phantoms.shop_priority)
	for id: String in order:
		if id in ["pairs", "forms"]:
			var result := _shop_unlock(state, id == "forms")
			if result != null:
				return result
		else:
			var quote := _progression.shop.preview(_catalog.upgrade(id), state.soul_upgrades.get(id, 0), state.economy.soul_shards)
			if quote.ok:
				return _progression.stage_purchase(state, id, quote)
	return null


func _shop_unlock(state: GameState, forms: bool) -> GameState:
	var rows: Dictionary = _catalog.awakening.forms if forms else _catalog.awakening.pairs
	var action := AwakeningQuote.Action.FORM if forms else AwakeningQuote.Action.PAIR
	for id: String in rows:
		if rows[id].price <= 0:
			continue
		var quote := _progression.awakening.preview(state.awakening, state.economy.soul_shards, -1, action, id)
		if quote.ok:
			return _progression.stage_awakening(state, quote)
	return null


func _talent(state: GameState) -> GameState:
	if not _catalog.talents.unlocked(state.awakening.ts, state.breakthroughs):
		return null
	var nodes: Dictionary = _catalog.talents.catalog().nodes
	for branch: String in _prioritized(PhantomState.TALENT_PRIORITIES, state.phantoms.talent_priority):
		for id: String in nodes:
			if nodes[id].branch != branch:
				continue
			var quote := _catalog.talents.quote(state.awakening.ts, state.breakthroughs, state.awakening.revision,
				state.talents, TalentSystem.PURCHASE, id)
			if quote.ok:
				return _progression.stage_talent(state, quote)
	return null


func _prioritized(default_order: Array, priority: String) -> Array:
	var ordered := default_order.duplicate()
	ordered.erase(priority)
	ordered.push_front(priority)
	return ordered
