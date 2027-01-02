extends Node

var session: LinhAnSession
var time_source: TimeSource
var save_root := "user://core_v3"


func _ready() -> void:
	var loaded := LinhAnConfigLoader.load_file()
	if loaded.config == null:
		push_error(loaded.error)
		get_tree().quit(1)
		return
	if time_source == null:
		time_source = SystemTimeSource.new()
	var clock := SessionClock.new(time_source)
	var store := LinhAnStore.new(loaded.config, false, save_root)
	session = LinhAnSession.new(loaded.config, clock, store)
	if not session.start():
		push_error(session.error)
		get_tree().quit(1)
		return
	print("Core V3 ready | Linh An config: %d sigils | UTC %d | elapsed %d ms" % [
		loaded.config.sigils.size(), clock.utc_seconds(), clock.elapsed_ms()
	])


func _process(_delta: float) -> void:
	if session != null and not session.tick():
		push_error(session.error)


func _notification(what: int) -> void:
	if session == null:
		return
	match what:
		NOTIFICATION_APPLICATION_PAUSED:
			if not session.suspend():
				push_error(session.error)
		NOTIFICATION_APPLICATION_RESUMED:
			if not session.resume():
				push_error(session.error)
				get_tree().quit(1)


func _exit_tree() -> void:
	if session != null and not session.suspend():
		push_error(session.error)
