class_name SystemTimeSource
extends TimeSource


func ticks_ms() -> int:
	return Time.get_ticks_msec()


func utc_seconds() -> int:
	return floori(Time.get_unix_time_from_system())


func utc_ms() -> int:
	return floori(Time.get_unix_time_from_system() * 1000.0)
