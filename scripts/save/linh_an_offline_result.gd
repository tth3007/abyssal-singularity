class_name LinhAnOfflineResult
extends RefCounted

## Presentation receipt for an already durable credit. No claim/mutation API.
var elapsed_ms := 0
var stones: Dictionary[String, BigDecimal] = {}


func has_rewards() -> bool:
	return not stones.is_empty()
