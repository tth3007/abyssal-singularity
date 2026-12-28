class_name RebirthHandler
extends RefCounted

var _config: RebirthConfig
var _reward_numerator := 0
var _reward_denominator := 1


class Preview extends ProgressionResult:
	var reward: BigNumber
	var balance_after: BigNumber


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


func preview(essence: BigNumber, balance: BigNumber, count: int) -> Preview:
	if essence.compare(_config.threshold) < 0:
		return Preview.new(ProgressionResult.Code.BELOW_THRESHOLD, "Rebirth requires more Essence.")
	if count >= int(BigNumber.EXACT_FLOAT_LIMIT) - 1:
		return _numeric_limit()
	var ratio := BigNumber.deserialize(essence.serialize()).div(_config.threshold)
	var raw := ratio.pow(_config.reward_exponent) if ratio != null else null
	if raw == null:
		return _numeric_limit()
	var reward := _floor_reward(ratio, raw)
	var total := balance.add(reward)
	if reward.compare(BigNumber.new()) <= 0 or total == null or total.compare(balance) <= 0:
		return _numeric_limit()
	var quote := Preview.new(ProgressionResult.Code.OK)
	quote.reward = reward
	quote.balance_after = total
	return quote


func _floor_reward(ratio: BigNumber, raw: BigNumber) -> BigNumber:
	var exact_decade := _exact_decade_reward(ratio)
	if exact_decade != null:
		return exact_decade
	var rounded_down := raw.floor_approx()
	if _reward_numerator <= 0 or raw.compare(BigNumber.parse("1e15")) >= 0:
		return rounded_down
	var boundary := raw.add(BigNumber.parse("0.5")).floor_approx()
	if boundary.compare(BigNumber.new()) == 0:
		return rounded_down
	var relative := raw.div(boundary)
	if relative.compare(BigNumber.parse("0.99999999999999")) < 0 \
			or relative.compare(BigNumber.parse("1.00000000000001")) > 0:
		return rounded_down
	# At a displayed integer boundary, compare ratio^numerator against
	# boundary^denominator to avoid a fractional power rounding over the floor.
	var lhs := ratio.pow(float(_reward_numerator))
	var rhs := boundary.pow(float(_reward_denominator))
	if lhs == null or rhs == null:
		return rounded_down
	return boundary if lhs.compare(rhs) >= 0 else boundary.sub(BigNumber.parse("1"))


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
