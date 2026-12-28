class_name AscensionConfig
extends RefCounted

var _fields: Dictionary

var max_level: int:
	get: return _fields.max_level
var ascension_level_bonus: int:
	get: return _fields.ascension_level_bonus
var ascension_gain_factor: BigNumber:
	get: return _fields.ascension_gain_factor
var ascension_cost_factor: BigNumber:
	get: return _fields.ascension_cost_factor


func _init(fields: Dictionary) -> void:
	_fields = fields.duplicate(true)
	_fields.make_read_only()
