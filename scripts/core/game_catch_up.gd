class_name GameCatchUp
extends RefCounted

# A job owns its unpublished state. Only GameManager can promote it after save.
var synthetic := false
var target: int
var seconds: int
var state: GameState
var runtime: GameRuntime


func _init(clock: OfflineClock, live: GameState, source: GameRuntime) -> void:
	target = clock.now()
	seconds = clock.elapsed_until(target)
	if seconds > 0:
		state = live.simulation_copy()
		runtime = source.fork_for_elapsed(state, seconds)
