extends GameManagerNode
## One separate manager with its own clock, runtime, persistence and command boundary.

const FIXTURES := preload("res://scripts/core/qa/qa_fixtures.gd")
const FOLDER := "qa_gm"
var speed := 1
var _normal: GameManagerNode
var _synthetic := false


func enter(normal: GameManagerNode, preferences := "") -> bool:
	if not GameBootstrap.qa_enabled() or is_started() or not normal._can_mutate() \
			or normal._saves == null or normal._parked or normal._saves._root != GameBootstrap.save_directory:
		return false
	var root := DirAccess.open(GameBootstrap.save_directory)
	if root == null or root.is_link(FOLDER):
		return false
	if not root.dir_exists(FOLDER) and root.make_dir(FOLDER) != OK:
		return false
	var directory := GameBootstrap.save_directory.path_join(FOLDER)
	var test_dir := DirAccess.open(directory)
	if test_dir == null or (not preferences.is_empty() and test_dir.is_link(preferences)):
		return false
	for slot: String in [SaveService.MAIN, SaveService.TEMP, SaveService.BACKUP]:
		if test_dir.is_link(slot):
			return false
	# No elapsed reward for time spent outside the fixture.
	GameBootstrap.start_from_storage(self, normal._catalog, directory, func() -> int: return 0)
	if not is_started():
		return false
	_clock = OfflineClock.new(_catalog.offline, _clock.checkpoint, normal._clock.now)
	var now := normal._clock.now()
	var status := normal._saves.save_game(normal._state, now, normal._runtime.simulation_remainder(), true)
	if status != SaveResult.Code.SAVED:
		return false
	normal._clock.checkpoint = now
	normal._since_save = 0.0
	normal._paused = true
	normal._parked = true
	_normal = normal
	_clock.checkpoint = _clock.now()
	return true


func leave() -> bool:
	if not _available() or save_game() != SaveResult.Code.SAVED:
		return false
	_paused = true
	_parked = true
	speed = 1
	var normal := _normal
	_normal = null
	normal._parked = false
	normal._paused = false
	normal._begin_offline()
	normal._returning = normal.is_catching_up()
	return true


func _available() -> bool:
	return _normal != null and _normal._parked and _can_mutate()


func command(field: String, value := "", id := "", ascension := "") -> String:
	if not _available() or _state.revision_full():
		return "status.unavailable"
	match field:
		"speed":
			if value not in ["1", "10", "100"]:
				return "gm.invalid"
			speed = value.to_int()
			return ""
		"offline":
			if value not in ["300", "3600", "28800"]:
				return "gm.invalid"
			# Only the staged job sees this interval. Never change the system or real clock.
			var target := _clock.now()
			var simulated := OfflineClock.new(_catalog.offline, target - value.to_int(),
				func() -> int: return target)
			_job = GameCatchUp.new(simulated, _state, _runtime, _catalog.game.tick_seconds)
			_synthetic = true
			offline_progress.emit(0.0)
			return ""
	var replace := field in ["scenario", "reset"]
	var candidate: GameState
	match field:
		"scenario":
			candidate = FIXTURES.scenario(_catalog, value)
		"reset":
			if value != "confirmed":
				return "gm.invalid"
			candidate = GameBootstrap.create_state(_catalog)
		_:
			candidate = FIXTURES.edit(_catalog, _state, field, value, id, ascension)
	if candidate == null:
		return "gm.invalid"
	if replace:
		candidate.awakening.revision = _state.awakening.revision + 1
	var remainder := 0.0 if replace else _runtime.simulation_remainder()
	var next := GameBootstrap.create_runtime(_catalog, candidate, remainder)
	var timestamp := _clock.now()
	_mutating = true
	if _saves.save_game(candidate, timestamp, remainder) != SaveResult.Code.SAVED:
		_mutating = false
		return "status.save_failed"
	_state = candidate
	_runtime = next
	_clock.checkpoint = timestamp
	_since_save = 0.0
	if replace:
		speed = 1
	state_changed.emit()
	_mutating = false
	return ""


func _process(delta: float) -> void:
	super(delta * speed)
	if _synthetic and not is_catching_up():
		_synthetic = false
		# A failed synthetic request has no pending wall time to retry.
		_blocked = false


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_synthetic = false
