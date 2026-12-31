extends RefCounted


func run() -> PackedStringArray:
	var failures := PackedStringArray()
	var pricing := RuneUpgradePricing.new(1.15, 100, 25, BigNumber.parse("10"))
	var base := BigNumber.parse("10")
	_expect(pricing.first_cost(base, 2, 1), "117431345.070028", "Ascended level 2 cost", failures)
	_expect(pricing.bulk_cost(base, 2), "21.5", "Two-level cost", failures)
	_expect(pricing.bulk_cost(base, 10), "203.037182380527", "Ten-level cost", failures)
	_expect(pricing.bulk_cost(base, 100), "78287496.7133526", "Hundred-level cost", failures)
	if pricing.first_cost(base, 1, 500).decimal_exponent() <= 308 or pricing.level_cap(100_000_000) != 0:
		failures.append("Continuous step index must guard overflow and preserve prices above 1e308.")
	for rank: int in [0, 1, 5, 100]:
		var cap := pricing.level_cap(rank)
		if pricing.steps.index(cap, rank) != pricing.steps.index(1, rank + 1):
			failures.append("Step discontinuity at rank %d" % rank)
		var sum := BigNumber.new()
		for level: int in range(1, 11):
			sum = sum.add(pricing.first_cost(base, level, rank))
		var bulk := pricing.bulk_cost(pricing.first_cost(base, 1, rank), 10)
		if absf(bulk.log10() - sum.log10()) > 1e-11:
			failures.append("Bulk differs from ten singles at rank %d" % rank)
	if pricing.level_cap(0) != 100 or pricing.level_cap(2) != 150:
		failures.append("The level cap must include the configured ascension bonus.")
	if pricing.level_cap(BigNumber.MAX_EXP) != 0:
		failures.append("An unrepresentable level cap must be rejected before multiplying.")
	if pricing.affordable_levels(base, BigNumber.parse("21.4999"), 4) != 1 \
			or pricing.affordable_levels(base, BigNumber.parse("21.5"), 4) != 2:
		failures.append("Buy Max must resolve both sides of an exact two-level cost.")
	var zero := BigNumber.new()
	if pricing.affordable_levels(zero, zero, 4) != 4:
		failures.append("A zero-cost Rune upgrade should still stop at the available level cap.")
	var smallest_growth := RuneUpgradePricing.new(1.000000000000001, 100, 25, base)
	_expect(smallest_growth.bulk_cost(base, 10), "100", "Near-one growth", failures)
	return failures


func _expect(
		actual: BigNumber, expected: String, label: String, failures: PackedStringArray
) -> void:
	var target := BigNumber.parse(expected)
	var tolerance := target.mul(BigNumber.parse("1e-12"))
	if actual == null or actual.compare(target.sub(tolerance)) < 0 \
			or actual.compare(target.add(tolerance)) > 0:
		failures.append("%s must equal %s within relative tolerance." % [label, expected])
