class_name GameConfig
extends RefCounted

var _fields: Dictionary

var tick_seconds: float:
	get: return _fields.tick_seconds
var autosave_seconds: float:
	get: return _fields.autosave_seconds


func _init(fields: Dictionary) -> void:
	_fields = fields.duplicate(true)
	_fields.make_read_only()
