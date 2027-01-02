extends Node

var clock: SessionClock
var linh_an_config: LinhAnConfig


func _ready() -> void:
	var loaded := LinhAnConfigLoader.load_file()
	if loaded.config == null:
		push_error(loaded.error)
		get_tree().quit(1)
		return
	linh_an_config = loaded.config
	clock = SessionClock.new(SystemTimeSource.new())
	print("Core V3 ready | Linh An config: %d sigils | UTC %d | elapsed %d ms" % [
		linh_an_config.sigils.size(), clock.utc_seconds(), clock.elapsed_ms()
	])
