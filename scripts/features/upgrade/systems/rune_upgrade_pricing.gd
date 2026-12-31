class_name RuneUpgradePricing
extends RefCounted

var _growth: BigNumber
var steps: RuneSteps
var _ascension_cost_factor: BigNumber
var _one := BigNumber.parse("1")


func _init(growth: float, base_cap: int, cap_bonus: int, ascension_cost_factor: BigNumber) -> void:
	_growth = BigNumber.parse(str(growth))
	steps = RuneSteps.new(base_cap, cap_bonus)
	_ascension_cost_factor = ascension_cost_factor


func level_cap(ascension: int) -> int:
	return steps.level_cap(ascension)


func first_cost(base: BigNumber, level: int, ascension: int) -> BigNumber:
	var n := steps.index(level, ascension)
	if n < 0:
		return null
	if base.compare(BigNumber.new()) == 0:
		return BigNumber.new()
	var level_growth := _growth.pow(float(n))
	var scaled := base.mul(level_growth)
	if scaled == null:
		return null
	return scaled.mul(_ascension_cost_factor.pow(float(ascension)))


func bulk_cost(first: BigNumber, count: int) -> BigNumber:
	if count < 0 or count > RuneSteps.LIMIT:
		return null
	if count == 0 or first.compare(BigNumber.new()) == 0:
		return BigNumber.new()
	return first.mul(_geometric_sum(count))


func affordable_levels(first: BigNumber, balance: BigNumber, limit: int) -> int:
	var low := 0
	var high := limit
	while low < high:
		@warning_ignore("integer_division")
		var middle := low + (high - low + 1) / 2
		var cost := bulk_cost(first, middle)
		if cost != null and cost.compare(balance) <= 0:
			low = middle
		else:
			high = middle - 1
	return low


func _geometric_sum(count: int) -> BigNumber:
	if count == 1:
		return _one
	# Pair the two halves of 1 + growth + ... to avoid subtracting near-equal values.
	@warning_ignore("integer_division")
	var half := count / 2
	var half_sum := _geometric_sum(half)
	if half_sum == null:
		return null
	var total := half_sum.mul(_one.add(_growth.pow(float(half))))
	if total == null or count % 2 == 0:
		return total
	return total.add(_growth.pow(float(count - 1)))
