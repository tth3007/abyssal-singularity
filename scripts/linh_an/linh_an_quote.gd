class_name LinhAnQuote
extends RefCounted

## A preview only. Never accepted as input to apply_*.
var levels := 0
var cost := BigDecimal.new()
var gain := BigDecimal.new()
var stones: Dictionary[String, BigDecimal] = {}
var reserves: Dictionary[String, BigDecimal] = {}
var rates: Dictionary[String, BigDecimal] = {}
var can_apply := false


func has_funds(state: LinhAnState) -> bool:
	if state.essence.compare(cost) < 0:
		return false
	for id in stones:
		if state.sigils[id].stones.compare(stones[id]) < 0:
			return false
	return true
