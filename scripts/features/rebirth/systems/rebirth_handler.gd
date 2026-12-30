class_name RebirthHandler
extends RefCounted

var _config: RebirthConfig
var _reward_numerator := 0
var _reward_denominator := 1


class Preview extends ProgressionResult:
	var reward: BigNumber
	var balance_after: BigNumber
	var revision := -1
	var cycle := -1
	var requirements: Array[Dictionary] = []

	func matches(current: Preview) -> bool:
		return ok and current.ok and revision == current.revision and cycle == current.cycle \
			and reward != null and reward.compare(current.reward) == 0 and balance_after != null \
			and balance_after.compare(current.balance_after) == 0


func _init(config: RebirthConfig) -> void:
	_config = config
	var decimal := String.num(config.reward_exponent, 6)
	if decimal.to_float() == config.reward_exponent:
		var fraction := decimal.get_slice(".", 1)
		_reward_denominator = int(10.0 ** fraction.length())
		_reward_numerator = decimal.replace(".", "").to_int()
		var divisor := _gcd(_reward_numerator, _reward_denominator)
		@warning_ignore("integer_division")
		_reward_numerator /= divisor
		@warning_ignore("integer_division")
		_reward_denominator /= divisor


func preview(essence: BigNumber, balance: BigNumber, count: int, reward_factor: float = 1.0) -> Preview:
	if essence.compare(_config.threshold) < 0:
		return Preview.new(ProgressionResult.Code.BELOW_THRESHOLD, "Rebirth requires more Essence.")
	if count >= int(BigNumber.EXACT_FLOAT_LIMIT) - 1:
		return _numeric_limit()
	var saved := essence.serialize()
	var ratio := BigNumber.deserialize(saved).div(_config.threshold)
	var raw := ratio.pow(_config.reward_exponent) if ratio != null else null
	var factor := BigNumber.parse(str(reward_factor))
	if raw != null and factor != null and reward_factor != 1.0:
		raw = raw.mul(factor)
	if raw == null or factor == null:
		return _numeric_limit()
	var reward := _floor_reward(saved, ratio, raw, factor)
	if reward == null:
		return _numeric_limit()
	var total := balance.add(reward)
	if reward.compare(BigNumber.new()) <= 0 or total == null or total.compare(balance) <= 0:
		return _numeric_limit()
	var quote := Preview.new(ProgressionResult.Code.OK)
	quote.reward = reward
	quote.balance_after = total
	return quote


func _floor_reward(saved: Dictionary, ratio: BigNumber, raw: BigNumber, factor: BigNumber) -> BigNumber:
	# Include the first decade above the exact range so a rounded estimate
	# at 1e15 still checks the boundary from below.
	if _reward_numerator > 0 and _reward_numerator <= RebirthBoundary.MAX_POWER \
			and _reward_denominator <= RebirthBoundary.MAX_POWER and int(raw.serialize().e) <= 15:
		var boundary := RebirthBoundary.new(
			saved, _config.threshold.serialize(), _reward_numerator, _reward_denominator, factor.serialize()
		)
		return boundary.floor_reward(raw)
	# Larger rewards retain the existing BigNumber approximation and exact decades.
	var exact_decade := _exact_decade_reward(ratio)
	if exact_decade != null:
		var exact := exact_decade.mul(factor)
		return exact.floor_approx() if exact != null else null
	return raw.floor_approx()


func _exact_decade_reward(ratio: BigNumber) -> BigNumber:
	if _reward_numerator <= 0 or float(_reward_numerator) >= BigNumber.EXACT_FLOAT_LIMIT:
		return null
	var digits := ratio.serialize()
	var shift := int(digits.e)
	var decade := BigNumber.parse("1e" + digits.e)
	if shift % _reward_denominator != 0 or ratio.compare(decade) != 0:
		return null
	@warning_ignore("integer_division")
	var root := BigNumber.parse("1e%d" % (shift / _reward_denominator))
	return root.pow(float(_reward_numerator))


func _gcd(a: int, b: int) -> int:
	while b != 0:
		var remainder := a % b
		a = b
		b = remainder
	return a


func _numeric_limit() -> Preview:
	return Preview.new(ProgressionResult.Code.NUMERIC_LIMIT, "Rebirth reward or count exceeds numeric limits.")
