class_name GameCatchUp
extends RefCounted

# A job owns its unpublished state. Only GameManager can promote it after save.
# Leave time for rendering and input at 60 Hz. The deadline, rather than a
# fixed tick count, lets fast devices finish more steps per rendered frame.
const FRAME_BUDGET_USEC := 12_000

var target: int
var seconds: int
var state: GameState
var runtime: GameRuntime
var _done := 0
var _total: int


func _init(clock: OfflineClock, live: GameState, source: GameRuntime, step: float) -> void:
	target = clock.now()
	seconds = clock.elapsed_until(target)
	if seconds > 0:
		state = live.simulation_copy()
		runtime = source.fork_for_elapsed(state, seconds)
		_total = floori((seconds + source.simulation_remainder()) / step)


func process_chunk() -> bool:
	var deadline := Time.get_ticks_usec() + FRAME_BUDGET_USEC
	_done += runtime.drain(-1, deadline)
	return not runtime.has_pending_step()


func progress() -> float:
	# Never report completion until persistence has succeeded.
	return float(_done) / maxi(_total, _done + 1)
