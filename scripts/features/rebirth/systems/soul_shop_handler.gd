class_name SoulShopHandler
extends RefCounted


class Preview extends ProgressionResult:
	var cost: BigNumber
	var balance_after: BigNumber
	var next_level: int


func preview(config: UpgradeConfig, level: int, balance: BigNumber) -> Preview:
	if config == null:
		return Preview.new(ProgressionResult.Code.UNKNOWN_UPGRADE, "Unknown Soul upgrade.")
	if config.has_max_level and level >= config.max_level:
		return Preview.new(ProgressionResult.Code.LEVEL_CAP, "Soul upgrade is at its level cap.")
	if level < 0 or level >= int(BigNumber.EXACT_FLOAT_LIMIT) - 1:
		return _numeric_limit()
	var cost := _price(config, level)
	if cost == null:
		return _numeric_limit()
	var quote := Preview.new(ProgressionResult.Code.OK)
	quote.cost = cost
	quote.next_level = level + 1
	if cost.compare(balance) > 0:
		quote.error_code = ProgressionResult.Code.INSUFFICIENT_SHARDS
		quote.message = "Insufficient Soul Shards."
		return quote
	quote.balance_after = balance.sub(cost)
	if quote.balance_after == null \
			or (cost.compare(BigNumber.new()) > 0 and quote.balance_after.compare(balance) >= 0):
		return _numeric_limit()
	return quote


func _price(config: UpgradeConfig, level: int) -> BigNumber:
	var base := config.base_cost.serialize()
	var places := int(base.e) + 1 if int(base.e) < 15 else 16
	var digits := String(base.m).replace(".", "").rstrip("0")
	if places >= digits.length() and places <= 15 and config.cost_growth == floorf(config.cost_growth) \
			and config.cost_growth < BigNumber.EXACT_FLOAT_LIMIT:
		var cost := digits.rpad(places, "0").to_int()
		if cost == 0:
			return BigNumber.new()
		var growth := int(config.cost_growth)
		# Integral growth is at least 2, so this loop takes at most 50 steps.
		for step: int in level:
			@warning_ignore("integer_division")
			if cost > 999_999_999_999_999 / growth:
				return _approximate_price(config, level)
			cost *= growth
		return BigNumber.parse(str(cost))
	return _approximate_price(config, level)


func _approximate_price(config: UpgradeConfig, level: int) -> BigNumber:
	# Fractional configs need a ceiling. Beyond 15 digits the wallet only
	# represents an approximate price, with no unit-resolution guarantee.
	var growth := BigNumber.parse(str(config.cost_growth))
	var raw := config.base_cost.mul(growth.pow(float(level)))
	return raw.ceil_approx() if raw != null else null


func _numeric_limit() -> Preview:
	return Preview.new(ProgressionResult.Code.NUMERIC_LIMIT, "Soul upgrade exceeds numeric limits.")
