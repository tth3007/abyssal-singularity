class_name GameClock
extends RefCounted

var step_seconds: float:
	get: return _step_seconds
var remainder_seconds: float:
	get: return _whole_steps * _step_seconds + _remainder_seconds

var _step_seconds: float
var _remainder_seconds: float = 0.0
var _whole_steps := 0
var _rounding_error: float = 0.0


func _init(tick_seconds: float, initial_remainder: float = 0.0) -> void:
	_remainder_seconds = initial_remainder
	_step_seconds = tick_seconds


func accumulate(elapsed: float) -> void:
	# Adding a long integral tick span to a nearly full accumulator can
	# round it up to a phantom tick. Keep exact spans separate instead.
	if elapsed >= _step_seconds and fmod(elapsed, _step_seconds) == 0.0:
		_whole_steps += roundi(elapsed / _step_seconds)
	else:
		_add_time(elapsed)


func has_step() -> bool:
	return _whole_steps > 0 or _remainder_seconds > _step_seconds or (
		_remainder_seconds == _step_seconds and _rounding_error <= 0.0
	)


func consume_step() -> void:
	if _whole_steps > 0:
		_whole_steps -= 1
	else:
		_add_time(-_step_seconds)


func _add_time(seconds: float) -> void:
	# Compensate for rounding when frame durations and fixed steps are interleaved.
	var adjusted := seconds - _rounding_error
	var total := _remainder_seconds + adjusted
	_rounding_error = (total - _remainder_seconds) - adjusted
	_remainder_seconds = total
