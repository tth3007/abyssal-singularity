extends RefCounted

const MAIN := SaveService.MAIN
const BACKUP := SaveService.BACKUP
const TEMP := SaveService.TEMP
const FUTURE := '{"schema_version":2}'
const BROKEN := '{"schema_version":1,"runes":'

var _catalog: ConfigCatalog
var _codec: SaveCodec
var _directory: String
var _failures := PackedStringArray()


class FailedReplace extends SaveService:
	func _rename(from: String, to: String) -> bool:
		return from != TEMP and super._rename(from, to)


class BadWrite extends SaveService:
	func _write_temp(_bytes: PackedByteArray) -> bool:
		return super._write_temp("{}".to_utf8_buffer())


func run(directory: String) -> PackedStringArray:
	_catalog = ConfigService.new().load_catalog()
	_codec = SaveCodec.new(_catalog, GameBootstrap.create_pricing(_catalog))
	_directory = directory
	_clear()
	_lifecycle()
	_clear()
	_recovery()
	_clear()
	_blocked_saves()
	_clear()
	_failed_writes()
	_clear()
	_offline_replace_failure()
	_clear()
	return _failures


func _lifecycle() -> void:
	var manager := GameManagerNode.new()
	var utc_now := func() -> int: return 100
	var status := GameBootstrap.start_from_storage(manager, _catalog, _directory, utc_now)
	if status != SaveResult.Code.EMPTY or not manager.is_started():
		_failures.append("A genuinely empty directory should start a new game.")
		manager.free()
		return
	manager._process(_catalog.game.autosave_seconds)
	var first := _read(MAIN)
	if _codec.decode(first).state == null:
		_failures.append("Autosave did not write a complete save.")
	manager._process(0.125)
	manager.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	var paused := _read(MAIN)
	var expected := manager.snapshot()
	if _read(BACKUP) != first or _codec.decode(paused).remainder != 0.125:
		_failures.append("Pause save did not retain the prior save and remainder.")
	manager.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	manager._process(0.125)
	for attempt: int in 2:
		var resumed := GameManagerNode.new()
		var code := GameBootstrap.start_from_storage(resumed, _catalog, _directory, utc_now)
		if code != SaveResult.Code.LOADED or resumed.snapshot() != expected or _read(MAIN) != paused:
			_failures.append("Repeated load changed progress, file or timestamp.")
		resumed._process(0.125)
		if resumed.snapshot() != manager.snapshot():
			_failures.append("Restored partial step did not complete at the original tick.")
		resumed.free()
	manager.free()


func _recovery() -> void:
	var fixture := FileAccess.get_file_as_string("res://tests/fixtures/saves/v0.json")
	_write(MAIN, BROKEN)
	_write(BACKUP, fixture)
	var saves := SaveService.new(_codec, _directory)
	var recovered := saves.load_game()
	if recovered.code != SaveResult.Code.RECOVERED_BACKUP or not recovered.migrated \
			or recovered.saved_at_unix != 42 or _read(MAIN) != BROKEN:
		_failures.append("Recovery must report the source and avoid writing during load.")
		return
	if saves.save_game(recovered.state, 100, 0.125) != SaveResult.Code.SAVED \
			or _read(BACKUP) != fixture or saves.load_game().migrated:
		_failures.append("Recovery rotated corrupt bytes over a valid backup.")
	var current := _read(MAIN)
	DirAccess.rename_absolute(_directory.path_join(MAIN), _directory.path_join(TEMP))
	var interrupted := saves.load_game()
	if interrupted.code != SaveResult.Code.RECOVERED_TEMP or interrupted.saved_at_unix != 100 \
			or saves.save_game(interrupted.state, 101, 0.0) != SaveResult.Code.SAVED \
			or _read(BACKUP) != current or FileAccess.file_exists(_directory.path_join(TEMP)):
		_failures.append("Failed to recover and protect an interrupted replacement.")


func _blocked_saves() -> void:
	var initial := GameBootstrap.create_state(_catalog)
	var valid := _codec.encode(initial, 1, 0.0)
	for pair: Array in [[BROKEN, "{}"], [FUTURE, valid], [valid, FUTURE]]:
		_write(MAIN, pair[0])
		_write(BACKUP, pair[1])
		var manager := GameManagerNode.new()
		var expected := SaveResult.Code.FUTURE_VERSION if FUTURE in pair else SaveResult.Code.CORRUPT
		if GameBootstrap.start_from_storage(manager, _catalog, _directory) != expected \
				or manager.is_started() or manager.save_game() != SaveResult.Code.UNAVAILABLE:
			_failures.append("Bootstrap accepted a corrupt or future save.")
		manager.free()
		var saves := SaveService.new(_codec, _directory)
		if saves.load_game().code != expected \
				or saves.save_game(initial, 2, 0.0) != SaveResult.Code.UNAVAILABLE \
				or _read(MAIN) != pair[0] or _read(BACKUP) != pair[1]:
			_failures.append("Blocked storage was writable.")
	_write(BACKUP, valid)
	var ambiguous := '{"schema_version":2,' + valid.substr(1)
	_write(MAIN, ambiguous)
	var duplicate := SaveService.new(_codec, _directory)
	if duplicate.load_game().code != SaveResult.Code.FUTURE_VERSION \
			or duplicate.save_game(initial, 2, 0.0) != SaveResult.Code.UNAVAILABLE:
		_failures.append("A duplicate version key hid a future schema.")
	_write(MAIN, valid)
	_write(TEMP, FUTURE)
	var protected := SaveService.new(_codec, _directory)
	if protected.load_game().code != SaveResult.Code.FUTURE_VERSION \
			or protected.save_game(initial, 2, 0.0) != SaveResult.Code.UNAVAILABLE or _read(TEMP) != FUTURE:
		_failures.append("A newer staged save must block replacement.")
	DirAccess.remove_absolute(_directory.path_join(TEMP))
	var active := SaveService.new(_codec, _directory)
	active.load_game()
	_write(MAIN, FUTURE)
	if active.save_game(initial, 2, 0.0) != SaveResult.Code.STORAGE_CHANGED or _read(MAIN) != FUTURE:
		_failures.append("Save overwrote a newer file placed after startup.")


func _failed_writes() -> void:
	var initial := GameBootstrap.create_state(_catalog)
	var original := _codec.encode(initial, 1, 0.0)
	_write(MAIN, original)
	for saves: SaveService in [BadWrite.new(_codec, _directory), FailedReplace.new(_codec, _directory)]:
		saves.load_game()
		if saves.save_game(initial, 2, 0.0) != SaveResult.Code.IO_ERROR or _read(MAIN) != original:
			_failures.append("Readback or replacement failure lost the committed save.")
	var saves := SaveService.new(_codec, _directory)
	saves.load_game()
	initial.runes.blood.level = 0
	if saves.save_game(initial, 3, 0.0) != SaveResult.Code.INVALID_STATE or _read(MAIN) != original:
		_failures.append("Invalid candidate changed the committed save.")


func _offline_replace_failure() -> void:
	var original := _codec.encode(GameBootstrap.create_state(_catalog), 10, 0.125)
	_write(MAIN, original)
	var saves := FailedReplace.new(_codec, _directory)
	var loaded := saves.load_game()
	var manager := GameManagerNode.new()
	var now := func() -> int: return 11
	var clock := OfflineClock.new(_catalog.offline, loaded.saved_at_unix, now)
	var runtime := GameBootstrap.create_runtime(_catalog, loaded.state, loaded.remainder)
	var purchases := RunePurchaseHandler.new(GameBootstrap.create_pricing(_catalog))
	manager.start(runtime, loaded.state, _catalog, purchases, saves, clock)
	var errors: Array[int] = []
	manager.save_failed.connect(func(code: SaveResult.Code) -> void: errors.append(code))
	while manager.is_catching_up():
		manager._process(1.0)
	if errors != [SaveResult.Code.IO_ERROR] or _read(MAIN) != original \
			or manager.snapshot() != loaded.state.snapshot() or manager.save_game() != SaveResult.Code.UNAVAILABLE:
		_failures.append("Failed offline replacement lost or published a reward.")
	manager.free()
	manager = GameManagerNode.new()
	GameBootstrap.start_from_storage(manager, _catalog, _directory, now)
	while manager.is_catching_up():
		manager._process(1.0)
	runtime.advance(1.0)
	if _read(MAIN) != _codec.encode(loaded.state, 11, 0.125) or manager.snapshot() != runtime.snapshot():
		_failures.append("Restart after failed replacement did not claim exactly once.")
	manager.free()


func _read(name: String) -> String:
	return FileAccess.get_file_as_string(_directory.path_join(name))


func _write(name: String, text: String) -> void:
	var file := FileAccess.open(_directory.path_join(name), FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _clear() -> void:
	for name: String in [MAIN, TEMP, BACKUP]:
		var path := _directory.path_join(name)
		if FileAccess.file_exists(path) and DirAccess.remove_absolute(path) != OK:
			_failures.append("Could not clean test save " + name)
