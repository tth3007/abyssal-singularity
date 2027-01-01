class_name GameFramePacer
extends RefCounted
## Bounds the fixed ticks run in one frame and coalesces UI refreshes at GM speeds.
## Time beyond the step limit stays in the runtime clock and runs on later frames.

var _since_publish := 0.0
var _pending := false


# Returns true when the caller should publish state_changed for this frame.
# At x1 every committing frame publishes; faster speeds publish at most once per interval.
func advance(runtime: GameRuntime, delta: float, speed: int, interval: float, after_step := Callable()) -> bool:
	var committed := runtime.advance(delta * speed, GameRuntime.FRAME_STEP_LIMIT, after_step)
	_pending = _pending or committed > 0
	if is_finite(delta) and delta > 0.0:
		_since_publish += delta
	if not _pending or (speed > 1 and _since_publish < interval):
		return false
	_pending = false
	_since_publish = 0.0
	return true
