extends Node

var clock: SessionClock


func _ready() -> void:
	clock = SessionClock.new(SystemTimeSource.new())
	print("Core V3 ready | UTC %d | elapsed %d ms" % [clock.utc_seconds(), clock.elapsed_ms()])
