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
	var growth := BigNumber.parse(str(config.cost_growth))
	var raw := config.base_cost.mul(growth.pow(float(level)))
	if raw == null:
		return _numeric_limit()
	var cost := raw.ceil_approx()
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


func _numeric_limit() -> Preview:
	return Preview.new(ProgressionResult.Code.NUMERIC_LIMIT, "Soul upgrade exceeds numeric limits.")
