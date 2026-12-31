class_name GameRuntime
extends RefCounted

var _state: GameState
var _clock: GameClock
var _income: EconomyIncomeSystem
var _production: Dictionary[String, RuneProductionSystem]
var _soul_effects: SoulUpgradeEffects
var _talents: TalentSystem
var _array: BreakthroughHandler
var _purification: PurificationSystem
var _milestones: Array[MasteryMilestoneConfig]
var resonance: ResonanceHandler
var _failed: bool = false


func _init(
		state: GameState, clock: GameClock, income: EconomyIncomeSystem,
		production: Dictionary[String, RuneProductionSystem], soul_effects: SoulUpgradeEffects,
		resonance_handler: ResonanceHandler = null, talents: TalentSystem = null,
		milestones: Array[MasteryMilestoneConfig] = [], array_rules: BreakthroughHandler = null,
		purification_system: PurificationSystem = null
) -> void:
	_state = state
	_clock = clock
	_income = income
	_production = production
	_soul_effects = soul_effects
	resonance = resonance_handler
	_talents = talents
	_milestones = milestones
	_array = array_rules
	_purification = purification_system


func advance(elapsed: float) -> int:
	if _failed or not is_finite(elapsed) or elapsed <= 0.0:
		return 0
	_clock.accumulate(elapsed)
	return drain()


func fork_for_elapsed(staged: GameState, seconds: int) -> GameRuntime:
	var clock := GameClock.new(_clock.step_seconds, simulation_remainder())
	clock.accumulate(seconds)
	return GameRuntime.new(staged, clock, _income, _production, _soul_effects, resonance, _talents, _milestones, _array, _purification)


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


func transcended() -> bool:
	return _talents != null and _state.awakening != null and _state.awakening.ts >= _talents.unlock_ts


func talent_bonuses(links: ResonanceHandler.Effects) -> TalentSystem.Effects:
	if not transcended():
		return TalentSystem.Effects.new()
	return _talents.effects(_state.awakening.ts, _state.talents, _state.unlocked_rune_ids().size(), links.active.size())


func mastery_bonus(id: String) -> float:
	return MasteryTiers.highest(_state.runes[id].mastery, _milestones) if transcended() else 0.0


func speed_factor(id: String, soul: SoulUpgradeEffects.Bonuses, links: ResonanceHandler.Effects,
		talents: TalentSystem.Effects) -> float:
	return links.speed(id, soul.speed) * talents.speed_for(_production[id].base_period)


func gain_factor(id: String, ascension: int, soul: SoulUpgradeEffects.Bonuses,
		links: ResonanceHandler.Effects, talents: TalentSystem.Effects) -> float:
	return links.gain(id, soul.ascension_gain, talents.gain_for(ascension)) \
		* refinement(id, ascension) * (1.0 + mastery_bonus(id))


func level_cost_factor() -> float:
	return resonance_bonuses().upgrade_cost * _factor("level_cost")


func _factor(id: String) -> float:
	return _array.factor(_state.breakthroughs, id) if _array != null else 1.0


func _amplification() -> float:
	return _purification.amplification(_state.purification.energy) if _purification != null else 1.0


func display_stats() -> Dictionary:
	var bonuses := soul_bonuses()
	var links := resonance_bonuses()
	var talents := talent_bonuses(links)
	var powers: Array[BigNumber] = []
	var total_speed := 0.0
	for id: String in _state.ordered_rune_ids():
		var rune := _state.runes[id]
		if rune.unlocked:
			powers.append(rune.power)
			total_speed += _production[id].speed(rune.level, speed_factor(id, bonuses, links, talents))
	return _income.display_stats(powers, total_speed, bonuses.multiplier,
		bonuses.exponent + links.exponent + talents.exponent, links.income * _factor("income"), _amplification())


func cycle_timing() -> Dictionary[String, Dictionary]:
	var timing: Dictionary[String, Dictionary] = {}
	var step := _clock.step_seconds
	var remainder := simulation_remainder()
	var soul := soul_bonuses()
	var links := resonance_bonuses()
	var talents := talent_bonuses(links)
	for id: String in _state.ordered_rune_ids():
		var rune := _state.runes[id]
		if not rune.unlocked:
			continue
		var speed_bonus: float = speed_factor(id, soul, links, talents)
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
	var talents := talent_bonuses(links)
	var powers: Array[BigNumber] = []
	var speeds: Dictionary[String, float] = {}
	var total_speed := 0.0
	var ids := _state.ordered_rune_ids()
	for id: String in ids:
		var rune := _state.runes[id]
		if rune.unlocked:
			var speed := _production[id].speed(rune.level, speed_factor(id, bonuses, links, talents))
			powers.append(rune.power)
			speeds[id] = speed
			total_speed += speed

	var step_seconds := _clock.step_seconds
	var essence := _income.essence_after_tick(
		_state.economy, powers, total_speed, step_seconds, bonuses.multiplier,
		bonuses.exponent + links.exponent + talents.exponent, links.income * _factor("income"), _amplification()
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
			speed_factor(id, bonuses, links, talents),
			gain_factor(id, _state.runes[id].ascension, bonuses, links, talents)
		)
		if rune == null:
			return false
		next_runes[id] = rune

	var next_purification := _state.purification
	if _purification != null and _state.breakthroughs > 0:
		next_purification = _purification.after_tick(_state.purification, step_seconds)
		if next_purification == null:
			return false

	# All potentially failing Rune and Purification work has finished. Read the original balance
	# before publishing the new Essence and the other outputs of this tick.
	if _array != null and _state.breakthroughs == _array.convergence_count:
		var credit := _array.passive_credit(_state.breakthroughs, _state.economy.essence, step_seconds,
			_state.dark_matter, _state.matter_remainder)
		if credit == null:
			return false
		_state.dark_matter = credit.amount
		_state.matter_remainder = credit.remainder
	_state.economy.essence = essence
	_state.runes = next_runes
	_state.purification = next_purification
	return true
