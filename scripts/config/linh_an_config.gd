class_name LinhAnConfig
extends RefCounted

## Ordered validated Linh Ấn data. Runtime systems receive it by composition.
var schema_version: int
var initial_sigil: String
var initial_essence: BigDecimal
var sigils: Array[SigilDefinition] = []


func find_sigil(id: String) -> SigilDefinition:
	for sigil in sigils:
		if sigil.id == id:
			return sigil
	return null
