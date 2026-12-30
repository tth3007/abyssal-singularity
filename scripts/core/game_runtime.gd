class_name GameRuntime
extends RefCounted

var _state: GameState
var _clock: GameClock
var _income: EconomyIncomeSystem
var _production: Dictionary[String, RuneProductionSystem]
var _soul_effects: SoulUpgradeEffects
var resonance: ResonanceHandler
var _failed: bool = false


func _init(
		state: GameState, clock: GameClock, income: EconomyIncomeSystem,
		production: Dictionary[String, RuneProductionSystem], soul_effects: SoulUpgradeEffects,
		resonance_handler: ResonanceHandler = null
) -> void:
	_state = state
	_clock = clock
	_income = income
	_production = production
	_soul_effects = soul_effects
	resonance = resonance_handler


func advance(elapsed: float) -> int:
	if _failed or not is_finite(elapsed) or elapsed <= 0.0:
		return 0
	_clock.accumulate(elapsed)
	return drain()


func fork_for_elapsed(staged: GameState, seconds: int) -> GameRuntime:
	var clock := GameClock.new(_clock.step_seconds, simulation_remainder())
	clock.accumulate(seconds)
	return GameRuntime.new(staged, clock, _income, _production, _soul_effects, resonance)


func has_pending_step() -> bool:
	return _clock.has_step()


func drain(limit: int = -1, deadline_usec: int = 0) -> int:
	var committed := 0
	while not _failed and _clock.has_step() and committed != limit:
		if not _step():
			_failed = true
			break
		_clock.consume_step()
		committed += 1
		if deadline_usec > 0 and Time.get_ticks_usec() >= deadline_usec:
			break
	return committed


func simulation_remainder() -> float:
	# The compensated clock can round an unconsumed fraction up to one step.
	var step := _clock.step_seconds
	const BELOW_ONE := 1.0 - 1.0 / BigNumber.EXACT_FLOAT_LIMIT
	return minf(_clock.remainder_seconds, step * BELOW_ONE)


func has_failed() -> bool:
	return _failed


func snapshot() -> Dictionary:
	return _state.snapshot()


func production(id: String) -> RuneProductionSystem:
	return _production.get(id)


func soul_bonuses() -> SoulUpgradeEffects.Bonuses:
	return _soul_effects.bonuses(_state.soul_upgrades)


func preview_soul_bonuses(id: String, level: int) -> SoulUpgradeEffects.Bonuses:
	var levels := _state.soul_upgrades.duplicate()
	levels[id] = level
	return _soul_effects.bonuses(levels)


func resonance_bonuses() -> ResonanceHandler.Effects:
	if resonance == null or (_state.resonance_links.is_empty() and resonance.awakening == null):
		return ResonanceHandler.Effects.new()
	return resonance.effects(_state.resonance_links, _state.unlocked_rune_ids(), _state.rebirth_count, _state.awakening)


func refinement(id: String, ascension: int) -> float:
	if _state.awakening == null:
		return 1.0
	return _state.awakening.gain_factor(resonance.awakening, id, ascension)


func display_stats() -> Dictionary:
	var bonuses := soul_bonuses()
	var links := resonance_bonuses()
	var powers: Array[BigNumber] = []
	var total_speed := 0.0
	for id: String in _state.ordered_rune_ids():
		var rune := _state.runes[id]
		if rune.unlocked:
			powers.append(rune.power)
			total_speed += _production[id].speed(rune.level, links.speed(id, bonuses.speed))
	return _income.display_stats(powers, total_speed, bonuses.multiplier, bonuses.exponent + links.exponent, links.income)


func cycle_timing() -> Dictionary[String, Dictionary]:
	var timing: Dictionary[String, Dictionary] = {}
	var step := _clock.step_seconds
	var remainder := simulation_remainder()
	var soul_speed := soul_bonuses().speed
	var links := resonance_bonuses()
	for id: String in _state.ordered_rune_ids():
		var rune := _state.runes[id]
		if not rune.unlocked:
			continue
		var speed_bonus: float = links.speed(id, soul_speed)
		var speed := _production[id].speed(rune.level, speed_bonus)
		var advance := speed * step
		if advance > 0.0 and is_finite(advance):
			var committed_remaining := _production[id].steps_to_cycle(rune, advance, speed_bonus) * step
			timing[id] = {
				"remaining": maxf(0.0, committed_remaining - remainder),
				"period": 1.0 / speed,
				"committed_remaining": committed_remaining,
				"step": step,
			}
	return timing


func _step() -> bool:
	var bonuses := soul_bonuses()
	var links := resonance_bonuses()
	var powers: Array[BigNumber] = []
	var speeds: Dictionary[String, float] = {}
	var total_speed := 0.0
	var ids := _state.ordered_rune_ids()
	for id: String in ids:
		var rune := _state.runes[id]
		if rune.unlocked:
			var speed := _production[id].speed(rune.level, links.speed(id, bonuses.speed))
			powers.append(rune.power)
			speeds[id] = speed
			total_speed += speed

	var step_seconds := _clock.step_seconds
	var essence := _income.essence_after_tick(
		_state.economy, powers, total_speed, step_seconds, bonuses.multiplier, bonuses.exponent + links.exponent, links.income
	)
	if essence == null:
		return false
	var next_runes: Dictionary[String, RuneState] = {}
	for id: String in ids:
		if not _state.runes[id].unlocked:
			next_runes[id] = _state.runes[id]
			continue
		var rune := _production[id].after_tick(
			_state.runes[id], speeds[id] * step_seconds,
			links.speed(id, bonuses.speed),
			links.gain(id, bonuses.ascension_gain, refinement(id, _state.runes[id].ascension))
		)
		if rune == null:
			return false
		next_runes[id] = rune

	_state.economy.essence = essence
	_state.runes = next_runes
	return true
