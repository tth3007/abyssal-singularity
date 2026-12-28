class_name RuneConfig
extends RefCounted

var _fields: Dictionary

var id: String:
	get: return _fields.id
var name: String:
	get: return _fields.name
var unlock_cost: BigNumber:
	get: return _fields.unlock_cost
var base_upgrade_cost: BigNumber:
	get: return _fields.base_upgrade_cost
var base_period: float:
	get: return _fields.base_period
var base_power: BigNumber:
	get: return _fields.base_power
var visual_id: String:
	get: return _fields.visual_id


func _init(fields: Dictionary) -> void:
	_fields = fields.duplicate(true)
	_fields.make_read_only()
