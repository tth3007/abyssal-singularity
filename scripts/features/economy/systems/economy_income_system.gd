class_name EconomyIncomeSystem
extends RefCounted

var _multiplier: BigNumber
var _exponent: float


func _init(config: EconomyConfig) -> void:
	_multiplier = BigNumber.parse(str(config.base_multiplier))
	_exponent = config.base_exponent


func essence_after_tick(
		current: EconomyState, powers: Array[BigNumber], speed: float, step_seconds: float,
		multiplier_bonus: float, exponent_bonus: float, income_bonus: float = 1.0
) -> BigNumber:
	var income := _income_at_speed(powers, speed * step_seconds, multiplier_bonus, exponent_bonus, income_bonus)
	return current.essence.add(income)


func display_stats(
		powers: Array[BigNumber], speed: float, multiplier_bonus: float,
		exponent_bonus: float, income_bonus: float = 1.0
) -> Dictionary:
	var multiplier := _effective_multiplier(multiplier_bonus)
	var income := _income_at_speed(powers, speed, multiplier_bonus, exponent_bonus, income_bonus)
	return {
		"income": income.serialize() if income != null else {},
		"multiplier": multiplier.serialize() if multiplier != null else {},
		"exponent": _exponent + exponent_bonus, "speed": speed,
	}


func _effective_multiplier(bonus: float) -> BigNumber:
	return _multiplier if bonus == 1.0 else _multiplier.mul(BigNumber.parse(str(bonus)))


func _income_at_speed(
		powers: Array[BigNumber], speed: float, multiplier_bonus: float, exponent_bonus: float, income_bonus: float = 1.0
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
	var income := income_power.mul(BigNumber.parse(str(speed)))
	if income != null and income_bonus != 1.0:
		income = income.mul(BigNumber.parse(str(income_bonus)))
	return income
