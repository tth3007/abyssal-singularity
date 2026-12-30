class_name RuneProductionSystem
extends RefCounted

const MICROS := 1_000_000.0
# Decimal phase values that survive Godot JSON without hidden tick state.
const PHASE_SCALE := 1e14

var base_period: float
var _cycle_units: float
var _base_speed: float
var _speed_per_level: float
var _base_power_gain: BigNumber
var _ascension_gain_factor: BigNumber


func _init(
	config: RuneConfig, speed_per_level: float, base_power_gain: BigNumber,
	ascension_gain_factor: BigNumber
) -> void:
	base_period = config.base_period
	_cycle_units = config.base_period * MICROS
	_base_speed = 1.0 / config.base_period
	_speed_per_level = speed_per_level
	_base_power_gain = base_power_gain
	_ascension_gain_factor = ascension_gain_factor


func speed(level: int, speed_bonus: float = 1.0) -> float:
	return _base_speed * (1.0 + _speed_per_level * (level - 1)) * speed_bonus


func gain_per_cycle(level: int, ascension: int, gain_bonus: float = 1.0) -> BigNumber:
	var gain := _base_power_gain.mul(BigNumber.parse(str(level)))
	if gain == null:
		return null
	if ascension > 0:
		gain = gain.mul(_ascension_gain_factor.pow(float(ascension)))
	if gain != null and gain_bonus != 1.0:
		gain = gain.mul(BigNumber.parse(str(gain_bonus)))
	return gain


# Accumulate in integer microseconds of base-period progress when both
# inputs round-trip exactly. The phase alone reconstructs the next tick,
# including after a level change or restore. Off-grid advances keep full precision.
func _uses_cycle_units(current: RuneState, advance: float, speed_bonus: float) -> bool:
	if _cycle_units < 1.0 or _cycle_units != roundf(_cycle_units) \
			or _cycle_units > PHASE_SCALE or advance * _cycle_units > PHASE_SCALE \
			or (speed_bonus == 1.0 and advance >= 1.0):
		return false
	var fraction := roundf(current.phase * _cycle_units) / _cycle_units
	if current.phase != fraction and current.phase != _stored_phase(fraction):
		return false
	if roundf(advance * _cycle_units) / _cycle_units == advance:
		return true
	# Reconstruct the source step and require exact integer microseconds
	# after both level and Soul speed factors. Never snap an off-grid step.
	var rate := speed(current.level, speed_bonus)
	var elapsed := roundf(advance / rate * MICROS)
	var bonus := roundf(_speed_per_level * MICROS)
	var extra := elapsed * bonus * (current.level - 1)
	if rate * (elapsed / MICROS) != advance or bonus / MICROS != _speed_per_level \
			or extra >= BigNumber.EXACT_FLOAT_LIMIT or fmod(extra, MICROS) != 0.0:
		return false
	var speed_units := roundf(speed_bonus * MICROS)
	var boosted := (elapsed + extra / MICROS) * speed_units
	return speed_units / MICROS == speed_bonus and boosted < BigNumber.EXACT_FLOAT_LIMIT \
			and fmod(boosted, MICROS) == 0.0 and boosted / MICROS == roundf(advance * _cycle_units)


func _stored_phase(fraction: float) -> float:
	return roundf(fraction * PHASE_SCALE) / PHASE_SCALE


# Read-only projection for the UI. Use the same cycle-unit rules as after_tick.
func steps_to_cycle(current: RuneState, advance: float, speed_bonus: float) -> float:
	if _uses_cycle_units(current, advance, speed_bonus):
		var remaining := _cycle_units - roundf(current.phase * _cycle_units)
		var per_step := roundf(advance * _cycle_units)
		if per_step > 0.0:
			return maxf(1.0, ceilf(remaining / per_step))
	return maxf(1.0, ceilf((1.0 - current.phase) / advance))


func after_tick(
		current: RuneState, phase_advance: float, speed_bonus: float = 1.0, gain_bonus: float = 1.0
) -> RuneState:
	var progress := current.phase + phase_advance
	# Beyond this boundary a float cannot resolve individual cycles or their remainder.
	if not is_finite(progress) or progress >= BigNumber.EXACT_FLOAT_LIMIT:
		return null
	var completed := floori(progress)
	var phase := progress - completed
	if _uses_cycle_units(current, phase_advance, speed_bonus):
		var units := roundf(current.phase * _cycle_units) + roundf(phase_advance * _cycle_units)
		completed = floori(units / _cycle_units)
		phase = _stored_phase((units - completed * _cycle_units) / _cycle_units)
	return _apply_cycles(current, completed, phase, gain_bonus)


func _apply_cycles(current: RuneState, completed: int, phase: float, gain_bonus: float) -> RuneState:
	var next_power := current.power
	var next_mastery := current.mastery
	var next_lifetime := current.mastery_lifetime
	if completed > 0:
		var cycles := BigNumber.parse(str(completed))
		var level_gain := gain_per_cycle(current.level, current.ascension, gain_bonus)
		if level_gain == null:
			return null
		next_power = current.power.add(level_gain.mul(cycles))
		next_mastery = current.mastery.add(cycles)
		next_lifetime = current.mastery_lifetime.add(cycles)
		if next_power == null or next_mastery == null or next_lifetime == null:
			return null

	var next := RuneState.new(next_power, phase, next_mastery)
	next.mastery_lifetime = next_lifetime
	next.level = current.level
	next.ascension = current.ascension
	return next
