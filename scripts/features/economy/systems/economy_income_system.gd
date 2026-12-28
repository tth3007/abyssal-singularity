class_name EconomyIncomeSystem
extends RefCounted

var _multiplier: BigNumber
var _exponent: float


func _init(config: EconomyConfig) -> void:
	_multiplier = BigNumber.parse(str(config.base_multiplier))
	_exponent = config.base_exponent


func essence_after_tick(
		current: EconomyState, powers: Array[BigNumber], speed: float, step_seconds: float,
		multiplier_bonus: float, exponent_bonus: float
) -> BigNumber:
	var power_product := BigNumber.parse("1")
	for power: BigNumber in powers:
		power_product = power_product.mul(power)
		if power_product == null:
			return null
	var scaled_power := power_product.mul(_multiplier)
	if scaled_power != null and multiplier_bonus != 1.0:
		scaled_power = scaled_power.mul(BigNumber.parse(str(multiplier_bonus)))
	if scaled_power == null:
		return null
	var income_power := scaled_power.pow(_exponent + exponent_bonus)
	if income_power == null:
		return null
	var income := income_power.mul(BigNumber.parse(str(speed * step_seconds)))
	return current.essence.add(income)
