class_name SigilDefinition
extends RefCounted

## Validated static specification. No player state or gameplay behavior.
const UNITS_PER_MS := 2 # One phase unit is half a millisecond.

var id: String
var name_vi: String
var stone_name_vi: String
var stone_short_vi: String
var cycle_seconds: int
var exchange_rate: BigDecimal
var unlock_essence: BigDecimal
var seal_costs: Array[BigDecimal] = []
var unlock_stones_each_prior: BigDecimal
var base_upgrade_cost: BigDecimal


func cycle_units() -> int:
	return cycle_seconds * 1000 * UNITS_PER_MS
