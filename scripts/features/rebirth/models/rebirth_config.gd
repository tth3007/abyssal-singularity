class_name RebirthConfig
extends RefCounted

var _fields: Dictionary

var threshold: BigNumber:
	get: return _fields.threshold
var reward_exponent: float:
	get: return _fields.reward_exponent


func _init(fields: Dictionary) -> void:
	_fields = fields.duplicate(true)
	_fields.make_read_only()
