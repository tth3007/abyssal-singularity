extends RefCounted
## QA commands operate on the active game, with the same atomic save boundary.

const FIXTURES := preload("res://scripts/core/qa/qa_fixtures.gd")

var _game: GameManagerNode
var speed: int:
	get:
		return _game._speed


func _init(game: GameManagerNode) -> void:
	_game = game


func _available() -> bool:
	return GameBootstrap.qa_enabled() and _game._can_mutate() and _game._saves != null \
		and _game._saves._root == GameBootstrap.save_directory and _game._saves._root.get_file() == "qa"


func command(field: String, value := "", id := "", ascension := "") -> String:
	if not _available() or _game._state.revision_full():
		return "status.unavailable"
	match field:
		"speed":
			if value not in ["1", "10", "100"]:
				return "gm.invalid"
			_game._speed = value.to_int()
			return ""
		"offline":
			if value not in ["300", "3600", "28800"]:
				return "gm.invalid"
			# Only the staged job sees this interval. Never change the system or real clock.
			var target := _game._clock.now()
			var simulated := OfflineClock.new(_game._catalog.offline, target - value.to_int(),
				func() -> int: return target)
			_game._job = GameCatchUp.new(simulated, _game._state, _game._runtime)
			_game._job.synthetic = true
			_game.offline_progress.emit(0.0)
			return ""
	var replace := field in ["scenario", "reset"]
	var candidate: GameState
	match field:
		"scenario":
			candidate = FIXTURES.scenario(_game._catalog, value)
		"reset":
			if value != "confirmed":
				return "gm.invalid"
			candidate = GameBootstrap.create_state(_game._catalog)
		_:
			candidate = FIXTURES.edit(_game._catalog, _game._state, field, value, id, ascension)
	if candidate == null:
		return "gm.invalid"
	if replace:
		candidate.awakening.revision = _game._state.awakening.revision + 1
	var remainder := 0.0 if replace else _game._runtime.simulation_remainder()
	var next := GameBootstrap.create_runtime(_game._catalog, candidate, remainder)
	var timestamp := _game._clock.now()
	_game._mutating = true
	if _game._saves.save_game(candidate, timestamp, remainder) != SaveResult.Code.SAVED:
		_game._mutating = false
		return "status.save_failed"
	_game._state = candidate
	_game._runtime = next
	_game._clock.checkpoint = timestamp
	_game._since_save = 0.0
	if replace:
		_game._speed = 1
	_game.state_changed.emit()
	_game._mutating = false
	return ""
