extends RefCounted

const SESSION := preload("res://scripts/core/qa/qa_session.gd")
const MAIN := SaveService.MAIN
const BACKUP := SaveService.BACKUP
const TEMP := SaveService.TEMP
var _failures := PackedStringArray()
var _time := 100000
var _catalog := ConfigService.new().load_catalog("res://data", true)
var _codec := SaveCodec.new(_catalog, GameBootstrap.create_pricing(_catalog))
var _root: String
var _test: String


func _now() -> int:
	return _time


func run(directory: String) -> PackedStringArray:
	_check(not SaveService.safe_directory("user://") and not SaveService.safe_directory("user://qa_gm")
		and not SaveService.safe_directory(SaveService.REAL) and SaveService.safe_directory(SaveService.QA), "only V2 roots allowed")
	var hashes_before := _seed_legacy(directory)
	_root = directory.path_join("core_v2/real")
	_test = directory.path_join("core_v2/qa")
	GameBootstrap.save_directory = _test
	var real := _boot(_root)
	_check(_load(_root).saved_at_unix == _time and not real.is_catching_up()
		and real.snapshot() == GameBootstrap.create_runtime(_catalog).snapshot(), "fresh real V2 ignores legacy")
	_check(_test == directory.path_join("core_v2/qa"), "separate QA namespace")
	real._process(0.125)
	real.save_game()
	real._process(0.5)
	real.save_game()
	var hashes := _hashes(_root)
	_check(SESSION.new(real).command("essence", "1e99") != "", "GM refuses production storage")
	real.free()
	var game := _boot(_test)
	var session := SESSION.new(game)
	_check(game.snapshot() == GameBootstrap.create_runtime(_catalog).snapshot()
		and _load(_test).saved_at_unix == _time and not game.is_catching_up(), "fresh QA ignores both legacy saves")
	game._process(15.0)
	_check(game.buy_levels("blood", "x1").ok and session.command("essence", "10") == ""
		and _load(_test).state.runes.blood.level == 2, "GM preserves ordinary gameplay in one save")
	_check(session.command("scenario", "ten-runes") == "" and game._state.unlocked_rune_ids().size() == 10
		and game.snapshot().awakening.ts == 0, "open runes without cycle gates")
	_check(session.command("scenario", "ts9-boundary") == "", "TS9 fixture")
	_check(not game._runtime.transcended() and game.snapshot().rebirth_count > 10, "current cycle gate")
	_check(game.rebirth(game.preview_rebirth()).ok and game._runtime.transcended(), "normal Rebirth")
	_check(session.command("scenario", "ts10-transcendence") == ""
		and game._runtime.mastery_bonus("blood") > 0, "earned Mastery")
	var quote := game.preview_talent("purchase", "huyet_no")
	_check(game.confirm_talent(quote).ok and not game.confirm_talent(quote).ok, "validated talent purchase")
	_invalid(session)
	_speed(session)
	_pacing(session)
	_offline(session)
	_time += 3
	game.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	_time += 2
	game.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	_check(game._job != null and game._job.seconds == 2, "only actual suspended time")
	_finish(game)
	var saved := game.snapshot()
	game.free()
	game = _boot(_test)
	_check(not game.is_catching_up() and game.snapshot() == saved, "no double QA offline on restart")
	_failures_and_kill(game)
	_check(_hashes(_root) == hashes and not FileAccess.file_exists(_root.path_join(TEMP)),
		"production V2 unchanged after GM and lifecycle")
	_check(_legacy_hashes(directory) == hashes_before, "Legacy real/QA bytes unchanged after resets and autosaves")
	GameBootstrap.save_directory = directory
	return _failures


func _seed_legacy(directory: String) -> Dictionary:
	var qa := directory.path_join("qa_gm")
	DirAccess.make_dir_absolute(qa)
	for root: String in [directory, qa]:
		for slot: String in [MAIN, BACKUP, TEMP]:
			var file := FileAccess.open(root.path_join(slot), FileAccess.WRITE)
			file.store_string(JSON.stringify({"schema_version": 6, "saved_at_unix": 1, "slot": slot,
				"lifetime": {"rebirth_count": 100}, "singularity": {"count": 10, "secret_seals": "10"}}))
			file.close()
	return _legacy_hashes(directory)


func _legacy_hashes(directory: String) -> Dictionary:
	var result := {}
	for root: String in [directory, directory.path_join("qa_gm")]:
		for slot: String in [MAIN, BACKUP, TEMP]:
			var path := root.path_join(slot)
			result[path] = FileAccess.get_sha256(path)
			_check(not result[path].is_empty(), "hash legacy " + path)
	return result


func _invalid(session: SESSION) -> void:
	var game := session._game
	var before := game.snapshot()
	var hashes := _hashes(_test)
	for row: Array in [
		["scenario", "unknown"], ["essence", "-1"], ["essence", "NaN"], ["essence", "1e99999999999999999999"],
		["soul_shards", "3.1"], ["soul_shards", "999999999999999999999"], ["cycle", "-1"], ["cycle", "9"],
		["rune", "101", "blood", "0"], ["rune", "0", "all", "1"], ["rune", "5", "missing", "2"],
		["rune", "20", "all", "-1"], ["rune", "1", "blood", "101"], ["speed", "0"], ["offline", "-1"], ["reset"]
	]:
		_check(session.command.callv(row) != "", "reject " + str(row))
	_check(before == game.snapshot() and hashes == _hashes(_test), "rejections never mutate")
	_check(session.command("essence", "1e65") == "" and game.snapshot().economy.essence.e == "65", "1e65")
	_check(session.command("essence", "1e150") == "" and game.snapshot().economy.essence.e == "150", "BigNumber")
	_check(session.command("soul_shards", "678") == "" and session.command("cycle", "15") == "", "resources")
	_check(session.command("rune", "150", "all", "2") == "" and session.command("rune", "1", "blood", "0") == ""
		and game.snapshot().runes.void.level == 150 and game.snapshot().runes.blood.level == 1, "individual and all")
	_check(_load(_test).state.snapshot() == game._state.snapshot(), "test reload")


func _speed(session: SESSION) -> void:
	var game := session._game
	for value: int in [1, 10, 100]:
		session.command("scenario", "ts3-formation")
		var control := GameBootstrap.create_runtime(_catalog, _load(_test).state)
		_check(session.command("speed", str(value)) == "", "speed allowed")
		game._process(0.25)
		_check(control.advance(0.25 * value) == value and game.snapshot() == control.snapshot(), "speed fixed ticks")


func _pacing(session: SESSION) -> void:
	var game := session._game
	var published := [0]
	var count := func() -> void: published[0] += 1
	session.command("speed", "1")
	game.state_changed.connect(count)
	for frame: int in 10:
		game._process(0.25)
	_check(published[0] == 10, "x1 publishes every committing frame")
	session.command("scenario", "ts3-formation")
	var control := GameBootstrap.create_runtime(_catalog, _load(_test).state)
	session.command("speed", "100")
	published[0] = 0
	for frame: int in 8:
		game._process(0.0625)
	_check(published[0] == 2 and game._since_save == 0.5, "GM speed coalesces refreshes and autosaves on real time")
	game._process(3.0)
	game.state_changed.disconnect(count)
	_check(game._runtime._clock.has_step(), "frame step limit defers ticks")
	_check(game.save_game() == SaveResult.Code.SAVED and control.advance(350.0) == 1400
		and game.snapshot() == control.snapshot()
		and GameBootstrap.create_runtime(_catalog, _load(_test).state).snapshot() == control.snapshot(),
		"save runs deferred ticks before writing")
	session.command("speed", "1")


func _offline(session: SESSION) -> void:
	session.command("reset", "confirmed")
	var game := session._game
	var before := game.snapshot()
	var bad := _test.path_join(TEMP)
	DirAccess.make_dir_absolute(bad)
	session.command("offline", "300")
	_finish(game)
	_check(game.snapshot() == before and _load(_root).state.awakening.ts == 0,
		"failed offline commit discards staged rewards")
	DirAccess.remove_absolute(bad)
	for seconds: int in [3600, 28800, 300]:
		# Fork both simulations before serialization. Test disk roundtrips independently.
		var control := GameBootstrap.create_runtime(_catalog, game._state.simulation_copy(),
			game._runtime.simulation_remainder())
		_check(session.command("offline", str(seconds)) == "" and game._job.seconds == seconds, "offline span")
		_check(session.command("reset", "confirmed") != "", "locked in catch-up")
		if seconds != 3600:
			_finish(game)
			var expected := BigNumber.deserialize(control.snapshot().economy.essence).add(
				BigNumber.parse("0.7").mul(BigNumber.parse(str(seconds))))
			_check(game._state.economy.essence.compare(expected) == 0, "fixed snapshot %d" % seconds)
			_check(_load(_test).state.snapshot() == game._state.snapshot(), "disk roundtrip %d" % seconds)
		else:
			game.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
			game.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
			_check(game.snapshot() == control.snapshot(), "interrupt discards pending test credit")


func _failures_and_kill(game: GameManagerNode) -> void:
	var session := SESSION.new(game)
	var before := game.snapshot()
	var temp := _test.path_join(TEMP)
	DirAccess.make_dir_absolute(temp)
	_check(session.command("reset", "confirmed") != "" and session.command("rune", "55", "blood", "1") != ""
		and game.snapshot() == before, "refused reset and edit")
	DirAccess.remove_absolute(temp)
	session.command("speed", "100")
	_check(session.command("reset", "confirmed") == "" and session.speed == 1
		and game.snapshot().awakening.ts == 0 and game._state.economy.essence.compare(BigNumber.new()) == 0,
		"confirmed reset restores pacing")
	session.command("scenario", "ts6-refinement")
	game.free()
	game = _boot(_test)
	_check(game.snapshot().awakening.ts == 6 and game._speed == 1, "restart opens current QA progress")
	game.free()


func _hashes(directory: String) -> Array:
	return [FileAccess.get_sha256(directory.path_join(MAIN)), FileAccess.get_sha256(directory.path_join(BACKUP))]


func _load(directory: String) -> SaveResult:
	return SaveService.new(_codec, directory).load_game()


func _boot(path: String) -> GameManagerNode:
	var manager := GameManagerNode.new()
	GameBootstrap.start_from_storage(manager, _catalog, path, _now)
	return manager


func _finish(manager: GameManagerNode) -> void:
	while manager.is_catching_up():
		manager._process(0.0)


func _check(ok: bool, message: String) -> void:
	if not ok:
		_failures.append(message)
