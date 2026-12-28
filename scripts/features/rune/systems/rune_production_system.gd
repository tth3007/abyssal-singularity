class_name RuneProductionSystem
extends RefCounted

var _base_speed: float
var _speed_per_level: float
var _base_power_gain: BigNumber


func _init(config: RuneConfig, speed_per_level: float, base_power_gain: BigNumber) -> void:
	_base_speed = 1.0 / config.base_period
	_speed_per_level = speed_per_level
	_base_power_gain = base_power_gain


func speed(level: int) -> float:
	return _base_speed * (1.0 + _speed_per_level * (level - 1))


func after_tick(current: RuneState, phase_advance: float) -> RuneState:
	var progress := current.phase + phase_advance
	# Beyond this boundary a float cannot resolve individual cycles or their remainder.
	if not is_finite(progress) or progress >= BigNumber.EXACT_FLOAT_LIMIT:
		return null
	var completed := floori(progress)
	var next_power := current.power
	var next_mastery := current.mastery
	if completed > 0:
		var cycles := BigNumber.parse(str(completed))
		var level_gain := _base_power_gain.mul(BigNumber.parse(str(current.level)))
		if level_gain == null:
			return null
		next_power = current.power.add(level_gain.mul(cycles))
		next_mastery = current.mastery.add(cycles)
		if next_power == null or next_mastery == null:
			return null

	var next := RuneState.new(next_power, progress - completed, next_mastery)
	next.level = current.level
	next.ascension = current.ascension
	return next
