class_name MasteryMilestoneConfig
extends RefCounted

var _fields: Dictionary

var id: String:
	get: return _fields.id
var bonus: float:
	get: return _fields.bonus
var threshold: BigNumber:
	get: return _fields.threshold


func _init(fields: Dictionary) -> void:
	_fields = fields.duplicate(true)
	_fields.make_read_only()
