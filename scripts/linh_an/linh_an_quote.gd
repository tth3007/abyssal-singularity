class_name LinhAnQuote
extends RefCounted

## A preview only. Never accepted as input to apply_*.
var sigil_id := ""
var seal := 0 # One-based, 0 outside an unlock.
var milestone := 0 # One-based, 0 outside a claim.
var reward: BigDecimal # Stones credited to sigil_id.
var progress: BigDecimal
var goal: BigDecimal
var levels := 0
var cost := BigDecimal.new()
var gain := BigDecimal.new()
var stones: Dictionary[String, BigDecimal] = {}
var reserves: Dictionary[String, BigDecimal] = {}
var rates: Dictionary[String, BigDecimal] = {}
var can_apply := false


## Keep ratios exact, even for half essence or values above 2^53.
func further_than(other: LinhAnQuote) -> bool:
	return progress.multiply(other.goal).compare(other.progress.multiply(goal)) > 0


func has_funds(state: LinhAnState) -> bool:
	if state.essence.compare(cost) < 0:
		return false
	for id in stones:
		if state.sigils[id].stones.compare(stones[id]) < 0:
			return false
	return true
