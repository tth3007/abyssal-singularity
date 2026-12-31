class_name EconomyIncomeSystem
extends RefCounted

var _multiplier: BigNumber
var _exponent: float


class Rates:
	var powers: Dictionary[String, BigNumber] = {}
	var speeds: Dictionary[String, float] = {}
	var speed_factors: Dictionary[String, float] = {}
	var raw: Dictionary[String, BigNumber] = {}
	var total := BigNumber.new()
	var speed := 0.0
	var income: BigNumber
	var multiplier: BigNumber
	var exponent: float

	func include(id: String, power: BigNumber, rate: float, factor: float) -> bool:
		if power == null or not is_finite(rate) or rate <= 0.0:
			return false
		powers[id] = power
		speeds[id] = rate
		speed_factors[id] = factor
		raw[id] = power.mul(BigNumber.from_factor(rate))
		total = total.add(raw[id])
		speed += rate
		return total != null and is_finite(speed)

	func attribution() -> Dictionary:
		var result := {}
		for id: String in raw:
			var share := raw[id].div(total)
			var amount := income.mul(share) if share != null else null
			result[id] = amount.serialize() if amount != null else BigNumber.new().serialize()
		return result

	func display() -> Dictionary:
		return {"income": income.serialize(), "multiplier": multiplier.serialize(),
			"exponent": exponent, "speed": speed}


func _init(config: EconomyConfig) -> void:
	_multiplier = BigNumber.parse(str(config.base_multiplier))
	_exponent = config.base_exponent


func calculate(rates: Rates, multiplier_bonus: float, exponent_bonus: float,
		income_bonus: float, amplification: float) -> bool:
	rates.multiplier = _multiplier.mul(BigNumber.from_factor(multiplier_bonus * amplification))
	rates.exponent = _exponent + exponent_bonus
	var scaled := rates.total.mul(rates.multiplier)
	if scaled == null:
		return false
	var raised := scaled.pow(rates.exponent)
	if raised == null:
		return false
	var income := raised.mul(BigNumber.from_factor(income_bonus))
	# UI attribution, online ticks and offline credit use identical wallet precision.
	rates.income = BigNumber.deserialize(income.serialize()) if income != null else null
	return rates.income != null
