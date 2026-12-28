class_name EconomyIncomeSystem
extends RefCounted

var _multiplier: BigNumber
var _exponent: float


func _init(config: EconomyConfig) -> void:
	_multiplier = BigNumber.parse(str(config.base_multiplier))
	_exponent = config.base_exponent


func essence_after_tick(
		current: EconomyState, power: BigNumber, speed: float, step_seconds: float
) -> BigNumber:
	var scaled_power := power.mul(_multiplier)
	if scaled_power == null:
		return null
	var income_power := scaled_power.pow(_exponent)
	if income_power == null:
		return null
	var income := income_power.mul(BigNumber.parse(str(speed * step_seconds)))
	return current.essence.add(income)
