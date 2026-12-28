class_name UpgradeConfig
extends RefCounted

var _fields: Dictionary

var id: String:
	get: return _fields.id
var base_cost: BigNumber:
	get: return _fields.base_cost
var cost_growth: float:
	get: return _fields.cost_growth
var effect_type: String:
	get: return _fields.effect_type
var effect_per_level: float:
	get: return _fields.effect_per_level
var has_max_level: bool:
	get: return _fields.max_level != null
var max_level: int:
	get: return int(_fields.max_level) if has_max_level else 0


func _init(fields: Dictionary) -> void:
	_fields = fields.duplicate(true)
	_fields.make_read_only()
