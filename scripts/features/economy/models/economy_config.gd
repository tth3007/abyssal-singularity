class_name EconomyConfig
extends RefCounted

var _fields: Dictionary

var cost_growth: float:
	get: return _fields.cost_growth
var speed_per_level: float:
	get: return _fields.speed_per_level
var base_power_gain: BigNumber:
	get: return _fields.base_power_gain
var base_multiplier: float:
	get: return _fields.base_multiplier
var base_exponent: float:
	get: return _fields.base_exponent


func _init(fields: Dictionary) -> void:
	_fields = fields.duplicate(true)
	_fields.make_read_only()
