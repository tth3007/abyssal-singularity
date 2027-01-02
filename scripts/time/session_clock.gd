class_name SessionClock
extends RefCounted

var _source: TimeSource
var _start_ms: int


func _init(source: TimeSource) -> void:
	_source = source
	_start_ms = source.ticks_ms()


func elapsed_ms() -> int:
	return _source.ticks_ms() - _start_ms


func utc_seconds() -> int:
	return _source.utc_seconds()


func utc_ms() -> int:
	return _source.utc_ms()
