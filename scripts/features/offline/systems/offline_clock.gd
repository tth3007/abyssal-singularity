class_name OfflineClock
extends RefCounted

# Unix seconds are used only at storage/lifecycle boundaries. Never move the
# checkpoint backwards, including when saving online during a clock rollback.
var checkpoint: int
var _utc_now: Callable
var _cap: int


func _init(config: OfflineConfig, saved_at: int, utc_now: Callable = Callable()) -> void:
	_cap = config.cap_seconds
	_utc_now = utc_now
	checkpoint = saved_at


func now() -> int:
	var utc := int(_utc_now.call()) if _utc_now.is_valid() else int(Time.get_unix_time_from_system())
	return maxi(checkpoint, utc)


func elapsed_until(target: int) -> int:
	return clampi(target - checkpoint, 0, _cap)
