class_name GameClock
extends RefCounted

var step_seconds: float:
	get: return _step_seconds
var remainder_seconds: float:
	get: return _remainder_seconds

var _step_seconds: float
var _remainder_seconds: float = 0.0
var _rounding_error: float = 0.0


func _init(tick_seconds: float, initial_remainder: float = 0.0) -> void:
	_remainder_seconds = initial_remainder
	_step_seconds = tick_seconds


func accumulate(elapsed: float) -> void:
	_add_time(elapsed)


func has_step() -> bool:
	return _remainder_seconds > _step_seconds or (
		_remainder_seconds == _step_seconds and _rounding_error <= 0.0
	)


func consume_step() -> void:
	_add_time(-_step_seconds)


func _add_time(seconds: float) -> void:
	# Compensate for rounding when frame durations and fixed steps are interleaved.
	var adjusted := seconds - _rounding_error
	var total := _remainder_seconds + adjusted
	_rounding_error = (total - _remainder_seconds) - adjusted
	_remainder_seconds = total
