class_name ResonancePairConfig
extends RefCounted

var _fields: Dictionary

var id: String:
	get: return _fields.id
var effect_type: String:
	get: return _fields.effect_type
var value: float:
	get: return _fields.value
var rune_ids: PackedStringArray:
	get: return PackedStringArray(_fields.rune_ids)


func _init(fields: Dictionary) -> void:
	_fields = fields.duplicate(true)
	_fields.make_read_only()
