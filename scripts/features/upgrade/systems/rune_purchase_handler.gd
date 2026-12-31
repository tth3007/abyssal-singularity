class_name RunePurchaseHandler
extends RefCounted

const FIXED_COUNTS := {"x1": 1, "x10": 10, "x100": 100}

var _pricing: RuneUpgradePricing


class Quote:
	var cost: BigNumber
	var result: PurchaseResult

	func _init(outcome: PurchaseResult, price: BigNumber = null) -> void:
		result = outcome
		cost = price


func _init(pricing: RuneUpgradePricing) -> void:
	_pricing = pricing


func level_cap(ascension: int) -> int:
	return _pricing.level_cap(ascension)


func quote_levels(
		mode: String, level: int, ascension: int, base_cost: BigNumber, balance: BigNumber, cost_factor: float = 1.0
) -> Quote:
	if mode != "max" and not FIXED_COUNTS.has(mode):
		return Quote.new(PurchaseResult.new(PurchaseResult.Code.INVALID_MODE, "Unknown buy mode."))
	var cap := _pricing.level_cap(ascension)
	if cap == 0:
		return _numeric_limit()
	var remaining := cap - level
	if remaining <= 0:
		return Quote.new(PurchaseResult.new(PurchaseResult.Code.LEVEL_CAP, "Rune is at its level cap."))
	var first := _pricing.first_cost(base_cost, level, ascension)
	if first != null and cost_factor != 1.0:
		first = first.mul(BigNumber.from_factor(cost_factor))
	if first == null:
		return _numeric_limit()
	var count: int
	if mode == "max":
		count = _pricing.affordable_levels(first, balance, remaining)
	else:
		count = mini(FIXED_COUNTS[mode], remaining)
	var cost := _pricing.bulk_cost(first, count)
	if cost == null:
		return _numeric_limit()
	if count == 0 or cost.compare(balance) > 0:
		return Quote.new(PurchaseResult.new(
			PurchaseResult.Code.INSUFFICIENT_ESSENCE, "Insufficient Essence."
		), first if count == 0 else cost)
	return Quote.new(PurchaseResult.new(PurchaseResult.Code.OK, "", count), cost)


func _numeric_limit() -> Quote:
	return Quote.new(PurchaseResult.new(PurchaseResult.Code.NUMERIC_LIMIT, "Price exceeds numeric limits."))
