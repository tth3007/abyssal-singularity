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
	_root = directory
	_test = directory.path_join(SESSION.FOLDER)
	var real := _boot()
	real._process(0.125)
	real.save_game()
	real._process(0.5)
	real.save_game()
	var expected := real.snapshot()
	var hashes := _hashes(_root)
	var session := SESSION.new()
	_check(session.enter(real), "enter isolated session")
	_check(real.save_game() == SaveResult.Code.UNAVAILABLE and not real.buy_levels("blood", "x1").ok,
		"parked game rejects mutations")
	_check(_hashes(_root) == hashes, "clean entry preserves both real files")
	_check(session.command("scenario", "ten-runes") == "" and session._state.unlocked_rune_ids().size() == 10
		and session.snapshot().awakening.ts == 0, "open runes without cycle gates")
	_check(session.command("scenario", "ts9-boundary") == "", "TS9 fixture")
	_check(not session._runtime.transcended() and session.snapshot().rebirth_count > 10, "current cycle gate")
	_check(session.rebirth(session.preview_rebirth()).ok and session._runtime.transcended(), "normal Rebirth")
	_check(session.command("scenario", "ts10-transcendence") == ""
		and session._runtime.mastery_bonus("blood") > 0, "earned Mastery")
	var quote := session.preview_talent("purchase", "khoi_nguyen")
	_check(session.confirm_talent(quote).ok and not session.confirm_talent(quote).ok, "validated talent purchase")
	_invalid(session)
	_speed(session)
	_offline(session)
	_time += 3
	for manager: GameManagerNode in [real, session]:
		manager.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	_time += 2
	for manager: GameManagerNode in [real, session]:
		manager.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	_finish(session)
	_check(_hashes(_root) == hashes and real.snapshot() == expected, "lifecycle preserves parked snapshot + hashes")
	var saved := session.snapshot()
	_check(session.leave() and session.speed == 1, "safe exit")
	_check(real._job != null and real._job.seconds == 5, "only actual elapsed time")
	var control := GameBootstrap.create_runtime(_catalog, _load(_root).state, 0.125)
	control.advance(5)
	_finish(real)
	_check(real.snapshot() == control.snapshot() and _hashes(_root)[1] == hashes[1], "catch up once, keep backup")
	session.free()
	real.free()
	real = _boot()
	_check(not real.is_catching_up() and real.snapshot() == control.snapshot(), "no double offline on restart")
	session = SESSION.new()
	_check(session.enter(real) and session.snapshot() == saved, "reopen prior test snapshot")
	_failures_and_kill(real, session)
	return _failures


func _invalid(session: SESSION) -> void:
	var before := session.snapshot()
	var hashes := _hashes(_test)
	for row: Array in [
		["scenario", "unknown"], ["essence", "-1"], ["essence", "NaN"], ["essence", "1e99999999999999999999"],
		["soul_shards", "3.1"], ["soul_shards", "999999999999999999999"], ["cycle", "-1"], ["cycle", "9"],
		["rune", "101", "blood", "0"], ["rune", "0", "all", "1"], ["rune", "5", "missing", "2"],
		["rune", "20", "all", "-1"], ["rune", "1", "blood", "101"], ["speed", "0"], ["offline", "-1"], ["reset"]
	]:
		_check(session.command.callv(row) != "", "reject " + str(row))
	_check(before == session.snapshot() and hashes == _hashes(_test), "rejections never mutate")
	_check(session.command("essence", "1e65") == "" and session.snapshot().economy.essence.e == "65", "1e65")
	_check(session.command("essence", "1e150") == "" and session.snapshot().economy.essence.e == "150", "BigNumber")
	_check(session.command("soul_shards", "678") == "" and session.command("cycle", "15") == "", "resources")
	_check(session.command("rune", "150", "all", "2") == "" and session.command("rune", "1", "blood", "0") == ""
		and session.snapshot().runes.void.level == 150 and session.snapshot().runes.blood.level == 1, "individual and all")
	_check(_load(_test).state.snapshot() == session.snapshot(), "test reload")


func _speed(session: SESSION) -> void:
	for value: int in [1, 10, 100]:
		session.command("scenario", "ts3-formation")
		var control := GameBootstrap.create_runtime(_catalog, _load(_test).state)
		_check(session.command("speed", str(value)) == "", "speed allowed")
		session._process(0.25)
		_check(control.advance(0.25 * value) == value and session.snapshot() == control.snapshot(), "speed fixed ticks")


func _offline(session: SESSION) -> void:
	session.command("reset", "confirmed")
	var before := session.snapshot()
	var bad := _test.path_join(TEMP)
	DirAccess.make_dir_absolute(bad)
	session.command("offline", "300")
	_finish(session)
	_check(session.snapshot() == before and _load(_root).state.awakening.ts == 0,
		"failed offline commit discards staged rewards")
	DirAccess.remove_absolute(bad)
	for seconds: int in [3600, 28800, 300]:
		# Fork both simulations before serialization. Test disk roundtrips independently.
		var control := GameBootstrap.create_runtime(_catalog, session._state.simulation_copy(),
			session._runtime.simulation_remainder())
		var reloaded := GameBootstrap.create_runtime(_catalog, _load(_test).state)
		_check(session.command("offline", str(seconds)) == "" and session._job.seconds == seconds, "offline span")
		_check(session.command("reset", "confirmed") != "" and not session.leave(), "locked in catch-up")
		if seconds != 3600:
			_finish(session)
			_check(control.advance(seconds) == seconds * 4, "complete tick count %d" % seconds)
			_check(control.snapshot() == session.snapshot(), "same online ticks %d" % seconds)
			_check(_load(_test).state.snapshot() == session.snapshot(), "disk roundtrip %d" % seconds)
			if seconds == 300:
				reloaded.advance(seconds)
				# Save v3 stores 15 significant digits. One extra reload can round the last place.
				var from_disk := BigNumber.deserialize(reloaded.snapshot().runes.blood.power)
				var live := BigNumber.deserialize(session.snapshot().runes.blood.power)
				_check(absf(from_disk.log10() - live.log10()) < 1e-13 and
					reloaded.snapshot().economy == session.snapshot().economy, "bounded extra reload rounding")
		else:
			session.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
			session.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
			_check(session.snapshot() == control.snapshot(), "interrupt discards pending test credit")


func _failures_and_kill(real: GameManagerNode, session: SESSION) -> void:
	var hashes := _hashes(_root)
	var before := session.snapshot()
	var temp := _test.path_join(TEMP)
	DirAccess.make_dir_absolute(temp)
	_check(session.command("reset", "confirmed") != "" and session.command("rune", "55", "blood", "1") != ""
		and not session.leave() and session.snapshot() == before and real._parked, "refused reset, edit and exit")
	DirAccess.remove_absolute(temp)
	_check(session.command("reset", "confirmed") == "" and session.snapshot().awakening.ts == 0, "reset only test")
	session.command("scenario", "ts6-refinement")
	session.free()
	real.free()
	real = _boot()
	_check(_hashes(_root) == hashes and not real._parked and real.snapshot().awakening.ts == 0, "kill restarts real")
	var rejected := SESSION.new()
	var real_temp := _root.path_join(TEMP)
	DirAccess.make_dir_absolute(real_temp)
	_check(not rejected.enter(real) and not real._parked and _hashes(_root) == hashes, "failed real flush refuses GM")
	DirAccess.remove_absolute(real_temp)
	rejected.free()
	var dirty := SESSION.new()
	real._process(2.0)
	_check(dirty.enter(real) and real.snapshot() == _load(_root).state.snapshot()
		and _hashes(_root)[1] == hashes[1], "flush dirty normal progress without rotating backup")
	dirty.free()
	real.free()


func _hashes(directory: String) -> Array:
	return [FileAccess.get_sha256(directory.path_join(MAIN)), FileAccess.get_sha256(directory.path_join(BACKUP))]


func _load(directory: String) -> SaveResult:
	return SaveService.new(_codec, directory).load_game()


func _boot() -> GameManagerNode:
	var manager := GameManagerNode.new()
	GameBootstrap.start_from_storage(manager, _catalog, _root, _now)
	return manager


func _finish(manager: GameManagerNode) -> void:
	while manager.is_catching_up():
		manager._process(0.0)


func _check(ok: bool, message: String) -> void:
	if not ok:
		_failures.append(message)
