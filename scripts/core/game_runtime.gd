class_name GameRuntime
extends RefCounted

# Online ticks run per frame at most; later frames run the rest of the clock.
const FRAME_STEP_LIMIT := 240

var _state: GameState
var _clock: GameClock
var _income: EconomyIncomeSystem
var _production: Dictionary[String, RuneProductionSystem]
var _soul_effects: SoulUpgradeEffects
var _talents: TalentSystem
var _array: BreakthroughHandler
var _purification: PurificationSystem
var _dark_hall: DarkHallSystem
var _milestones: Array[MasteryMilestoneConfig]
var resonance: ResonanceHandler
var _rate_key: Array = []
var _cached_rates: EconomyIncomeSystem.Rates
var last_credit: BigNumber
var _failed: bool = false


func _init(
		state: GameState, clock: GameClock, income: EconomyIncomeSystem,
		production: Dictionary[String, RuneProductionSystem], soul_effects: SoulUpgradeEffects,
		resonance_handler: ResonanceHandler = null, talents: TalentSystem = null,
		milestones: Array[MasteryMilestoneConfig] = [], array_rules: BreakthroughHandler = null,
		purification_system: PurificationSystem = null, dark_hall: DarkHallSystem = null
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
	_dark_hall = dark_hall


# A negative max_steps runs every pending step. Zero elapsed only drains pending steps.
func advance(elapsed: float, max_steps := -1, after_step := Callable()) -> int:
	if _failed or not is_finite(elapsed) or elapsed < 0.0:
		return 0
	if elapsed > 0.0:
		_clock.accumulate(elapsed)
	var committed := 0
	while _clock.has_step() and committed != max_steps:
		if not _step(_clock.step_seconds):
			_failed = true
			break
		_clock.consume_step()
		if after_step.is_valid():
			after_step.call()
		committed += 1
	return committed


func fork_for_elapsed(staged: GameState, seconds: int) -> GameRuntime:
	var clock := GameClock.new(_clock.step_seconds, simulation_remainder())
	var fork := GameRuntime.new(staged, clock, _income, _production, _soul_effects,
		resonance, _talents, _milestones, _array, _purification, _dark_hall)
	fork._failed = seconds < 0 or (seconds > 0 and not fork._step(seconds))
	return fork


func simulation_remainder() -> float:
	# The compensated clock can round an unconsumed fraction up to one step.
	var step := _clock.step_seconds
	const BELOW_ONE := 1.0 - 1.0 / BigNumber.EXACT_FLOAT_LIMIT
	return minf(_clock.remainder_seconds, step * BELOW_ONE)


func has_failed() -> bool:
	return _failed


func snapshot(for_ui := false, include_runes := false) -> Dictionary:
	var result := _state.snapshot()
	var rates := _rates()
	if for_ui and rates != null:
		result["stats"] = rates.display()
	if include_runes and rates != null:
		result["cycle_timing"] = cycle_timing(rates)
		result["rune_income"] = rates.attribution()
	if rates != null:
		for id: String in rates.powers:
			result.runes[id].power = rates.powers[id].serialize()
	return result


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


# Exclude balances (except Energy), phases and counters between Mastery tiers.
# Commands increment revision. Include the relevant build inputs for detached probes.
func _rate_inputs() -> Array:
	var key := [_state.purification.energy, _state.breakthroughs, _state.rebirth_count,
		_state.soul_upgrades.duplicate(), _state.resonance_links.duplicate(), _state.talents.duplicate()]
	if _state.awakening != null:
		var build := _state.awakening
		key.append_array([build.ts, build.revision, build.selected, build.slots.duplicate(),
			build.purchased_pairs.duplicate(), build.purchased_forms.duplicate(), build.ranks.duplicate()])
	for id: String in _state.runes:
		var rune := _state.runes[id]
		key.append_array([rune.unlocked, rune.level, rune.ascension, mastery_bonus(id)])
	return key


func _rates() -> EconomyIncomeSystem.Rates:
	var key := _rate_inputs()
	if _cached_rates != null and key == _rate_key:
		return _cached_rates
	var rates := EconomyIncomeSystem.Rates.new()
	var bonuses := soul_bonuses()
	var links := resonance_bonuses()
	var talents := talent_bonuses(links)
	for id: String in _state.ordered_rune_ids():
		var rune := _state.runes[id]
		if not rune.unlocked:
			continue
		var factor := speed_factor(id, bonuses, links, talents)
		var speed := _production[id].speed(rune.level, factor, rune.ascension)
		var bonus := gain_factor(id, rune.ascension, bonuses, links, talents)
		if not rates.include(id, _production[id].power(rune.level, rune.ascension, bonus), speed, factor):
			return null
	var global := links.income * (_array.income_factor(_state.breakthroughs) if _array != null else 1.0)
	if not _income.calculate(rates, bonuses.multiplier, bonuses.exponent + links.exponent + talents.exponent,
			global, _amplification()):
		return null
	_rate_key = key
	_cached_rates = rates
	return rates


func display_stats() -> Dictionary:
	var rates := _rates()
	return rates.display() if rates != null else {}


func cycle_timing(rates: EconomyIncomeSystem.Rates = null) -> Dictionary[String, Dictionary]:
	var timing: Dictionary[String, Dictionary] = {}
	if rates == null:
		rates = _rates()
	var step := _clock.step_seconds
	for id: String in rates.speeds:
		var speed := rates.speeds[id]
		var ticks := _production[id].steps_to_cycle(_state.runes[id], speed * step, rates.speed_factors[id])
		timing[id] = {"remaining": maxf(0.0, ticks * step - simulation_remainder()),
			"period": 1.0 / speed, "committed_remaining": ticks * step, "step": step}
	return timing


# One fixed online tick or one whole offline interval. All reads precede publication.
func _step(step_seconds: float) -> bool:
	var rates := _rates()
	if rates == null:
		return false
	var gain := rates.income.mul(BigNumber.from_factor(step_seconds))
	var essence := _state.economy.essence.add(gain)
	if essence == null:
		return false
	var next_runes := _state.runes.duplicate()
	for id: String in rates.speeds:
		var rune := _production[id].after_tick(_state.runes[id],
			rates.speeds[id] * step_seconds, rates.speed_factors[id])
		if rune == null:
			return false
		next_runes[id] = rune

	var next_purification := _state.purification
	if _purification != null and _state.breakthroughs > 0:
		next_purification = _purification.after_tick(_state.purification, step_seconds,
			_dark_hall.energy_factor(_state.dark_hall_levels) if _dark_hall != null else 1.0)
		if next_purification == null:
			return false

	# All potentially failing Rune and Purification work has finished. Read the original balance
	# before publishing the new Essence and the other outputs of this tick.
	if _array != null and _state.breakthroughs == _array.convergence_count:
		var credit := _array.passive_credit(_state.breakthroughs, _state.economy.essence, step_seconds,
			_state.dark_matter, _state.matter_remainder,
			_dark_hall.passive_factor(_state.dark_hall_levels) if _dark_hall != null else 1.0)
		if credit == null:
			return false
		_state.dark_matter = credit.amount
		_state.matter_remainder = credit.remainder
	last_credit = gain
	_state.economy.essence = essence
	_state.runes = next_runes
	_state.purification = next_purification
	return true
