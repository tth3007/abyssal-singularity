extends RefCounted

const PAUSE := Node.NOTIFICATION_APPLICATION_PAUSED
const RESUME := Node.NOTIFICATION_APPLICATION_RESUMED
const MAIN := SaveService.MAIN
const BACKUP := SaveService.BACKUP
const TEMP := SaveService.TEMP

var _catalog := ConfigService.new().load_catalog()
var _codec := SaveCodec.new(_catalog, GameBootstrap.create_pricing(_catalog))
var _failures := PackedStringArray()
var _directory: String
var _utc := 100


func run(directory: String) -> PackedStringArray:
	_directory = directory
	_fresh_start_across_second()
	_lifecycle()
	_interrupted()
	_failed_commit()
	_recovery()
	_boundaries()
	_capped_batch()
	for slot: String in [MAIN, BACKUP, TEMP]:
		var path := directory.path_join(slot)
		if FileAccess.file_exists(path) and DirAccess.remove_absolute(path) != OK:
			_failures.append("Offline fixture cleanup failed.")
	return _failures


func _now() -> int:
	return _utc


func _boot(expected: SaveResult.Code = SaveResult.Code.LOADED) -> GameManagerNode:
	var manager := GameManagerNode.new()
	var code := GameBootstrap.start_from_storage(manager, _catalog, _directory, _now)
	if code != expected:
		_failures.append("Unexpected offline load status: " + SaveResult.Code.keys()[code])
	return manager


func _write(data: String, slot: String = MAIN) -> void:
	var file := FileAccess.open(_directory.path_join(slot), FileAccess.WRITE)
	file.store_string(data)
	file.close()


func _read(slot: String = MAIN) -> String:
	return FileAccess.get_file_as_string(_directory.path_join(slot))


func _finish(manager: GameManagerNode) -> void:
	for frame: int in 2000:
		if not manager.is_catching_up():
			return
		manager._process(30.0)
	_failures.append("Offline job never completed.")


func _locked(manager: GameManagerNode) -> bool:
	return manager.save_game() == SaveResult.Code.UNAVAILABLE \
			and manager.buy_rune("flame").error_code == PurchaseResult.Code.UNAVAILABLE \
			and manager.buy_levels("blood", "x1").error_code == PurchaseResult.Code.UNAVAILABLE


# The wall clock can cross a second between the first save and the manager start.
func _fresh_start_across_second() -> void:
	var reads := [1000]
	var ticking := func() -> int:
		reads[0] += 1
		return reads[0]
	var manager := GameManagerNode.new()
	var code := GameBootstrap.start_from_storage(manager, _catalog, _directory, ticking)
	if code != SaveResult.Code.EMPTY or manager.is_catching_up() or _locked(manager):
		_failures.append("A fresh game claimed offline time for its own startup.")
	manager.free()
	manager = GameManagerNode.new()
	GameBootstrap.start_from_storage(manager, _catalog, _directory, ticking)
	if not manager.is_catching_up():
		_failures.append("A saved game did not claim its elapsed time.")
	manager.free()
	for slot: String in [MAIN, BACKUP, TEMP]:
		if FileAccess.file_exists(_directory.path_join(slot)):
			DirAccess.remove_absolute(_directory.path_join(slot))


func _lifecycle() -> void:
	var manager := _boot(SaveResult.Code.EMPTY)
	if manager.is_catching_up() or _codec.decode(_read()).saved_at_unix != _utc:
		_failures.append("First launch attempted to claim time since epoch.")
	manager._process(0.125)
	manager.notification(PAUSE)
	var paused := _read()
	_utc += 1
	manager.notification(PAUSE)
	manager._process(20.0)
	if not _locked(manager) or _read() != paused:
		_failures.append("Paused state advanced or was saved twice.")
	manager.notification(RESUME)
	manager.notification(RESUME)
	_finish(manager)
	var online := GameBootstrap.create_runtime(_catalog)
	online.advance(1.125)
	if manager.snapshot() != online.snapshot() or _codec.decode(_read()).remainder != 0.125:
		_failures.append("Pause/resume lost partial time or claimed a tick twice.")
	manager._process(0.125)
	online.advance(0.125)
	_utc -= 50
	manager.notification(PAUSE)
	if _codec.decode(_read()).saved_at_unix != 101 or manager.snapshot() != online.snapshot():
		_failures.append("Clock rollback lowered checkpoint or lost tick boundary.")
	manager.notification(RESUME)
	manager.free()
	for now: int in [51, 101]:
		_utc = now
		manager = _boot()
		manager.notification(RESUME)
		if manager.is_catching_up() or manager.snapshot() != online.snapshot():
			_failures.append("Zero or negative elapsed time yielded a reward.")
		manager.free()


func _interrupted() -> void:
	_utc = 5101
	var before := _read()
	var manager := _boot()
	var initial := manager.snapshot()
	if not manager.is_catching_up() or not _locked(manager) or manager.snapshot() != initial:
		_failures.append("A partial chunk escaped the transaction.")
	manager.notification(PAUSE)
	manager.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	manager.notification(RESUME)
	manager.free()
	if _read() != before:
		_failures.append("Interrupted chunk overwrote its recovery point.")
	var loaded := _codec.decode(before)
	var online := GameBootstrap.create_runtime(_catalog, loaded.state, loaded.remainder)
	online = online.fork_for_elapsed(loaded.state, _utc - loaded.saved_at_unix)
	manager = _boot()
	var events: Array[int] = []
	manager.offline_completed.connect(func(seconds: int, gain: Dictionary) -> void:
		events.append(seconds)
		if not _locked(manager) or BigNumber.deserialize(gain).compare(BigNumber.new()) <= 0:
			_failures.append("Completion reentered the transaction or lost gain.")
	)
	_finish(manager)
	manager.notification(RESUME)
	if manager.snapshot() != online.snapshot() or events != [5000] or manager.is_catching_up():
		_failures.append("Retry or repeated resume awarded the wrong duration.")
	manager.free()


func _failed_commit() -> void:
	_utc += 1
	var original := _read()
	var manager := _boot()
	var initial := manager.snapshot()
	var failures: Array[int] = []
	manager.save_failed.connect(func(code: SaveResult.Code) -> void: failures.append(code))
	var future := '{"schema_version":10}'
	_write(future, TEMP)
	_finish(manager)
	manager._process(100.0)
	if failures != [SaveResult.Code.STORAGE_CHANGED] or _read(TEMP) != future \
			or _read() != original or manager.snapshot() != initial or not _locked(manager):
		_failures.append("Storage failure published progress or overwrote future data.")
	_boot(SaveResult.Code.FUTURE_VERSION).free()
	DirAccess.remove_absolute(_directory.path_join(TEMP))
	manager.retry_offline()
	_finish(manager)
	var loaded := _codec.decode(original)
	var online := GameBootstrap.create_runtime(_catalog, loaded.state, loaded.remainder)
	online.advance(1.0)
	if manager.snapshot() != online.snapshot() or _codec.decode(_read()).saved_at_unix != _utc:
		_failures.append("Retry did not commit exactly one offline interval.")
	manager.free()


func _recovery() -> void:
	var fixture := _codec.encode(GameBootstrap.create_state(_catalog), 42, 0.0)
	_write(fixture, BACKUP)
	_write("{")
	_utc = 43
	var manager := _boot(SaveResult.Code.RECOVERED_BACKUP)
	_finish(manager)
	var loaded := _codec.decode(fixture)
	var online := GameBootstrap.create_runtime(_catalog, loaded.state)
	online.advance(1.0)
	if _read() != _codec.encode(loaded.state, _utc, 0.0) or _read(BACKUP) != fixture:
		_failures.append("Recovery failed to preserve the V2 backup.")
	manager.free()


func _boundaries() -> void:
	var clock := OfflineClock.new(_catalog.offline, 0, _now)
	if clock.elapsed_until(28799) != 28799 or clock.elapsed_until(28800) != 28800 \
			or clock.elapsed_until(28801) != 28800:
		_failures.append("Eight-hour cap boundary changed.")
	var step := _catalog.game.tick_seconds
	var almost := step * (1.0 - 1.0 / BigNumber.EXACT_FLOAT_LIMIT)
	var runtime := GameBootstrap.create_runtime(_catalog, null, almost)
	if runtime.advance(100.0) != 400 or runtime.simulation_remainder() != almost:
		_failures.append("Integral elapsed time rounded a fraction into an extra tick.")


func _capped_batch() -> void:
	for seconds: int in [28800, 32400]:
		var state := GameBootstrap.create_state(_catalog)
		for rune: RuneState in state.runes.values():
			rune.unlocked = true
			rune.phase = 0.25
		var runtime := GameBootstrap.create_runtime(_catalog, state)
		var expected := BigNumber.deserialize(runtime.display_stats().income).mul(BigNumber.parse("28800"))
		_write(_codec.encode(state, 100, 0.125))
		_utc = 100 + seconds
		var manager := _boot()
		manager._process(0.0)
		if manager.is_catching_up() or manager._state.economy.essence.compare(expected) != 0 \
				or manager.cycle_presentation_remainder() != 0.125 or _codec.decode(_read()).saved_at_unix != _utc:
			_failures.append("Capped interval must commit once in one frame")
		for id: String in _catalog.rune_ids():
			var cycles := 0.25 + 28800.0 / _catalog.rune(id).base_period
			var rune := manager._state.runes[id]
			if rune.mastery.compare(BigNumber.parse(str(floori(cycles)))) != 0 \
					or rune.mastery_lifetime.compare(rune.mastery) != 0 or not is_equal_approx(rune.phase, fmod(cycles, 1.0)):
				_failures.append("Wrong batch phase or counters for " + id)
		var committed := manager.snapshot()
		manager.free()
		manager = _boot()
		if manager.is_catching_up() or manager.snapshot() != committed:
			_failures.append("Relaunch reclaimed capped time")
		manager.free()
