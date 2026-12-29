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
	_lifecycle()
	_interrupted()
	_failed_commit()
	_recovery()
	_boundaries()
	_benchmark()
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


func _lifecycle() -> void:
	var manager := _boot(SaveResult.Code.EMPTY)
	if manager.is_catching_up() or FileAccess.file_exists(_directory.path_join(MAIN)):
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
	manager._process(60.0)
	if not manager.is_catching_up() or not _locked(manager) or manager.snapshot() != initial:
		_failures.append("A partial chunk escaped the transaction.")
	manager.notification(PAUSE)
	manager.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	manager.notification(RESUME)
	manager._process(1.0)
	manager.free()
	if _read() != before:
		_failures.append("Interrupted chunk overwrote its recovery point.")
	var loaded := _codec.decode(before)
	var online := GameBootstrap.create_runtime(_catalog, loaded.state, loaded.remainder)
	online.advance(_utc - loaded.saved_at_unix)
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
	var future := '{"schema_version":2}'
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
	var fixture := FileAccess.get_file_as_string("res://tests/fixtures/saves/v0.json")
	_write(fixture, BACKUP)
	_write("{")
	_utc = 43
	var manager := _boot(SaveResult.Code.RECOVERED_BACKUP)
	_finish(manager)
	var loaded := _codec.decode(fixture)
	var online := GameBootstrap.create_runtime(_catalog, loaded.state)
	online.advance(1.0)
	if _read() != _codec.encode(loaded.state, _utc, 0.0) or _read(BACKUP) != fixture:
		_failures.append("Recovery failed to migrate before simulation or damaged the backup.")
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


func _benchmark() -> void:
	var state := GameBootstrap.create_state(_catalog)
	for rune: RuneState in state.runes.values():
		rune.unlocked = true
		rune.level = 4
	state.runes.blood.power = BigNumber.parse("1.25e410")
	state.economy.essence = BigNumber.parse("1e400")
	state.rebirth_count = 3
	state.buy_mode = "max"
	_write(_codec.encode(state, 0, 0.125))
	_utc = 100000
	var manager := _boot()
	_measure_chunks(manager)
	var online := GameBootstrap.create_runtime(_catalog, state, 0.125)
	var started := Time.get_ticks_usec()
	var steps := online.advance(28800.0)
	var elapsed := Time.get_ticks_usec() - started
	print("Online fixed steps / 10 runes: %d us, %d ticks, %.1f us/tick" % [
		elapsed, steps, float(elapsed) / maxi(steps, 1),
	])
	if steps != 115200 or manager.snapshot() != online.snapshot() \
			or _read() != _codec.encode(state, _utc, 0.125):
		_failures.append("Capped run differed from online ticks or reset large economy.")
	manager.free()
	manager = _boot()
	if manager.is_catching_up() or manager.snapshot() != online.snapshot():
		_failures.append("Relaunch reclaimed capped time or changed the saved state.")
	manager.free()


func _measure_chunks(manager: GameManagerNode) -> void:
	var progress: Array[float] = []
	manager.offline_progress.connect(func(value: float) -> void: progress.append(value))
	var start := Time.get_ticks_usec()
	var durations := PackedInt64Array()
	while manager.is_catching_up() and durations.size() < 120000:
		var frame := Time.get_ticks_usec()
		manager._process(30.0)
		durations.append(Time.get_ticks_usec() - frame)
	var elapsed := Time.get_ticks_usec() - start
	if not durations.is_empty():
		durations.sort()
		print("Offline 8h / 10 runes: %d us, %d chunks, p95 %d us, max %d us" % [
			elapsed, durations.size(), durations[ceili(0.95 * durations.size()) - 1], durations[-1]
		])
	if progress.size() < 2 or progress.back() != 1.0:
		_failures.append("Capped catch-up did not yield or complete.")
	for i: int in range(1, progress.size()):
		if progress[i] <= progress[i - 1]:
			_failures.append("Offline progress must increase.")
			break
