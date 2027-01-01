class_name GamePhantomController
extends RefCounted
## Owned by the one live GameManager, including after QA scenario/save replacement.
## No scheduler is installed on offline forks.

const CODE := ProgressionResult.Code
var _state_get: Callable
var _runtime_get: Callable
var _active: Callable
var _can_mutate: Callable
var _commit: Callable
var _catalog: ConfigCatalog
var _rules: PhantomSystem
var _actions: GamePhantomActions


func _init(catalog: ConfigCatalog, progression: GameProgression, purchases: RunePurchaseHandler,
		state_get: Callable, runtime_get: Callable, active: Callable, can_mutate: Callable, commit: Callable) -> void:
	_catalog = catalog
	_rules = catalog.phantoms
	_actions = GamePhantomActions.new(catalog, progression, purchases) if progression != null else null
	_state_get = state_get
	_runtime_get = runtime_get
	_active = active
	_can_mutate = can_mutate
	_commit = commit


func _state() -> GameState:
	return _state_get.call()


func _runtime() -> GameRuntime:
	return _runtime_get.call()


func available() -> bool:
	return _state().awakening != null and _rules.available(_state().breakthroughs)


func warning_enabled() -> bool:
	return _state().phantoms.warning


func mode() -> String:
	return _state().buy_mode


func choose_mode(value: String) -> String:
	if value == "max" or value in RunePurchaseHandler.FIXED_COUNTS:
		_state().buy_mode = value
	return mode()


func priority_options(kind: String) -> Array:
	return (PhantomState.SHOP_PRIORITIES if kind == "soul_shop" else PhantomState.TALENT_PRIORITIES).duplicate()


func view() -> Dictionary:
	var state := _state()
	var result := state.phantoms.snapshot()
	result["rows"] = _rules.view(state.phantoms, state.breakthroughs)
	result["energy"] = state.purification.energy.serialize()
	result["energy_rate"] = _catalog.purification.view(state.purification, state.breakthroughs > 0,
		_catalog.dark_hall.energy_factor(state.dark_hall_levels)).tiers.crystal.output_per_second
	result["mode"] = state.buy_mode
	return result


func preview_purchase(id: String) -> PhantomQuote:
	var state := _state()
	if not _active.call() or state.awakening == null:
		return PhantomQuote.new(CODE.UNAVAILABLE)
	return _rules.quote(state.phantoms, state.breakthroughs, state.purification.energy, state.awakening.revision, id)


func amplification(energy: BigNumber) -> float:
	return _catalog.purification.amplification(energy)


func purchase(expected: PhantomQuote, suppress_warning := false) -> ProgressionResult:
	if not _can_mutate.call() or _state().awakening == null:
		return ProgressionResult.unavailable()
	if expected == null:
		return ProgressionResult.new(CODE.STALE_QUOTE)
	var quote := preview_purchase(expected.id)
	if not quote.matches(expected):
		return quote if not quote.ok and not expected.ok else ProgressionResult.new(CODE.STALE_QUOTE)
	var staged := _state().progression_copy()
	staged.purification.energy = quote.after
	staged.phantoms.owned.append(quote.id)
	if quote.id not in ["ascension", "rebirth"]:
		staged.phantoms.enabled.append(quote.id)
	if suppress_warning:
		staged.phantoms.warning = false
	return _commit.call(staged, quote)


func set_enabled(id: String, enabled: bool) -> ProgressionResult:
	if not _can_mutate.call():
		return ProgressionResult.unavailable()
	var state := _state()
	if id not in state.phantoms.owned or state.breakthroughs < _rules.gate(id):
		return ProgressionResult.new(CODE.LOCKED)
	if enabled and id == "rebirth" and state.phantoms.minimum_reward.compare(BigNumber.new()) <= 0:
		return ProgressionResult.new(CODE.INVALID_TARGET)
	if (id in state.phantoms.enabled) == enabled:
		return ProgressionResult.new(CODE.OK)
	var staged := state.progression_copy()
	if enabled:
		staged.phantoms.enabled.append(id)
	else:
		staged.phantoms.enabled.erase(id)
		if id == "rebirth":
			staged.phantoms.pending_rebirth = false
	return _commit.call(staged, ProgressionResult.new(CODE.OK))


func set_minimum(text: String) -> ProgressionResult:
	if not _can_mutate.call() or "rebirth" not in _state().phantoms.owned:
		return ProgressionResult.unavailable()
	var value := BigNumber.parse(text.strip_edges()) if text.length() <= 48 else null
	if value == null or value.compare(BigNumber.new()) <= 0 or value.compare(value.floor_approx()) != 0:
		return ProgressionResult.new(CODE.INVALID_TARGET)
	var staged := _state().progression_copy()
	staged.phantoms.minimum_reward = value
	staged.phantoms.pending_rebirth = false
	return _commit.call(staged, ProgressionResult.new(CODE.OK))


func set_priority(kind: String, value: String) -> ProgressionResult:
	if not _can_mutate.call() or kind not in ["soul_shop", "talent"] or kind not in _state().phantoms.owned:
		return ProgressionResult.unavailable()
	var staged := _state().progression_copy()
	if kind == "soul_shop" and value in PhantomState.SHOP_PRIORITIES:
		staged.phantoms.shop_priority = value
	elif kind == "talent" and value in PhantomState.TALENT_PRIORITIES:
		staged.phantoms.talent_priority = value
	else:
		return ProgressionResult.new(CODE.INVALID_TARGET)
	return _commit.call(staged, ProgressionResult.new(CODE.OK))


func set_warning(enabled: bool) -> ProgressionResult:
	if not _can_mutate.call() or not available():
		return ProgressionResult.unavailable()
	var staged := _state().progression_copy()
	staged.phantoms.warning = enabled
	return _commit.call(staged, ProgressionResult.new(CODE.OK))


# Called only after an actual online tick has committed and its clock step was consumed.
# A batch stages each valid action against the preceding staged state and saves once.
func tick() -> void:
	if not _active.call() or _state().awakening == null or _actions == null:
		return
	var live := _state()
	live.phantoms.advance_cooldowns()
	if live.phantoms.enabled.is_empty() or live.revision_full():
		return
	var working := live
	var did_reset := false
	if working.phantoms.pending_rebirth:
		if not _actions.eligible_rebirth(working, _runtime()):
			working.phantoms.pending_rebirth = false
		elif not working.phantoms.ready("rebirth"):
			return
		else:
			var next := _actions.plan(working, _runtime(), "rebirth")
			if next != null:
				next.phantoms.pending_rebirth = false
				next.phantoms.cooldowns["rebirth"] = _rules.cooldown_ticks
				_commit.call(next, ProgressionResult.new(CODE.OK))
				return
	for id: String in PhantomSystem.ORDER:
		if not working.phantoms.ready(id) or working.breakthroughs < _rules.gate(id) or working.revision_full():
			continue
		if did_reset and id == "rebirth":
			continue
		var runtime := _runtime() if working == live else _runtime().fork_for_elapsed(working, 0)
		var before_ready := id == "ascension" and _actions.eligible_rebirth(working, runtime)
		var next := _actions.plan(working, runtime, id)
		if next == null:
			continue
		next.phantoms.cooldowns[id] = _rules.cooldown_ticks
		if id in ["ascension", "rebirth"]:
			did_reset = true
			next.phantoms.pending_rebirth = before_ready
		working = next
	if working != live:
		_commit.call(working, ProgressionResult.new(CODE.OK))
