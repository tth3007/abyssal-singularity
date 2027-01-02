class_name LinhAnConfig
extends RefCounted

## All nine sigils use the same ordered set of six milestones.
class Milestone extends RefCounted:
	var requires_ascension: bool
	var target: int
	var reward: BigDecimal

	func reached(level: int, ascensions: int) -> bool:
		return (ascensions if requires_ascension else level) >= target


## Ordered validated Linh Ấn data. Runtime systems receive it by composition.
var schema_version: int
var initial_sigil: String
var initial_essence: BigDecimal
var line_levels: Array[int] = []
var bonus_percent_per_tier: int
var focus_units_per_ms: int
var milestones: Array[Milestone] = []
var sigils: Array[SigilDefinition] = []


func find_sigil(id: String) -> SigilDefinition:
	for sigil in sigils:
		if sigil.id == id:
			return sigil
	return null
