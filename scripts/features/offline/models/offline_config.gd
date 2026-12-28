class_name OfflineConfig
extends RefCounted

var _fields: Dictionary

var cap_seconds: int:
	get: return _fields.cap_seconds
var automation: bool:
	get: return _fields.automation


func _init(fields: Dictionary) -> void:
	_fields = fields.duplicate(true)
	_fields.make_read_only()
