extends SceneTree

var _checks := 0
var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, label: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		printerr("FAIL: ", label)


func _run() -> void:
	for suite: Callable in [_namespace, _wallet_progress, _time, _atomicity, _presets_reset, _progression]:
		if suite.call() != true:
			printerr("Incomplete QA suite: ", suite.get_method())
			quit(1)
			return
	if _failures != 0 or _checks == 0:
		printerr("%d failed / %d R7 QA checks" % [_failures, _checks])
		quit(1)
		return
	print("R7 QA PASS: %d checks" % _checks)
	quit(0)


func _namespace() -> bool:
	var f := LinhAnQaFixture.new()
	_check(f.store.qa_path_valid(), "dedicated QA test path")
	var actual := LinhAnQaStore.new(f.config)
	_check(actual.qa_path_valid(), "default V3 QA profile")
	for bad: String in ["user://", "user://core_v3/real", "user://core_v2",
			"user://r7-test-1-2/../core_v3", "user://r7-test-1-2/real", "/tmp"]:
		var store := LinhAnQaStore.new(f.config, bad)
		_check(not store.qa_path_valid(), "reject path " + bad)
		_check(store.read() == null and not store.error.is_empty(), "reject read " + bad)
		_check(not store.write(LinhAnState.new(f.config), f.clock.wall), "reject write " + bad)
	# A real profile can exist next to QA test data; no R7 action touches it.
	var real := LinhAnStore.new(f.config, false, f.directory)
	real.read()
	_check(real.write(LinhAnState.new(f.config), f.clock.wall), "seed isolated real sentinel")
	var path := f.directory.path_join("real").path_join(LinhAnStore.PRIMARY)
	var bytes := FileAccess.get_file_as_bytes(path)
	_check(f.session.start(), "start normal QA session")
	_check(f.session.set_essence("100"), "write QA")
	_check(f.session.reset_qa(), "reset QA")
	_check(FileAccess.get_file_as_bytes(path) == bytes, "real sentinel untouched")
	_check(f.cleanup(), "clean test root")
	return true


func _wallet_progress() -> bool:
	var f := LinhAnQaFixture.new()
	_check(f.session.start(), "start")
	_check(f.session.set_essence("123456789012345678901234567890.5"), "exact big essence")
	_check(f.committed().state.essence.serialize() == "123456789012345678901234567890.5",
		"exact essence round-trip")
	_check(f.session.set_stones("kim", "900719925474099300000000"), "exact big stones")
	_check(f.committed().state.sigils["kim"].stones.serialize() == "900719925474099300000000",
		"exact stones round-trip")
	var before := f.encoded()
	for invalid: String in ["", " ", "-2", "1e9", "0.1", "01", "1.0"]:
		_check(not f.session.set_essence(invalid), "reject essence " + invalid)
	_check(not f.session.set_stones("kim", "0.5"), "reject fractional stone")
	_check(not f.session.set_stones("moc", "5"), "reject locked balance")
	_check(not f.session.set_stones("not_id", "1"), "reject unknown id")
	_check(f.encoded() == before, "invalid wallet edits unchanged")
	var wallet := f.wallet()
	wallet["hoa"] = "2"
	_check(not f.session.set_wallet("0", wallet) and f.encoded() == before, "batch rollback")
	wallet["hoa"] = "0"
	wallet["kim"] = "7"
	_check(f.session.set_wallet("3.5", wallet), "batch wallet atomic")
	_check(f.committed().state.essence.serialize() == "3.5" and
		f.committed().state.sigils["kim"].stones.serialize() == "7", "batch persisted")
	before = f.encoded()
	_check(not f.session.set_progress("thuy", 1, 0), "cannot skip locked prefix")
	_check(not f.session.set_progress("kim", 51, 0), "reject cap overflow")
	_check(not f.session.set_progress("kim", 49, 1), "reject ascension floor")
	_check(not f.session.set_progress("kim", 300, 11), "reject ascension overflow")
	_check(not f.session.set_progress("kim", 0, 0), "reset is the only relock")
	_check(not f.session.set_progress("kim", 4, -1), "reject negative ascension")
	_check(f.encoded() == before, "bad progress no write")
	_check(f.session.set_progress("kim", 50, 1), "ascension minimum valid")
	_check(f.session.set_progress("moc", 1, 0), "unlock only next row")
	_check(f.session.set_progress("kim", 300, 10), "max 300/10")
	_check(f.session.snapshot().is_valid(f.config), "valid whole state")
	_check(f.committed().state.sigils["kim"].level == 300, "progress persisted")
	_check(f.cleanup(), "clean test root")
	return true


func _time() -> bool:
	var f := LinhAnQaFixture.new()
	_check(f.session.start(), "start")
	# At Lv 1, focused Kim produces three stones per 20 seconds; carry a partial phase.
	_check(f.session.advance_online_ms(5500), "online partial")
	_check(f.session.snapshot().sigils["kim"].phase_units == 16500, "phase remainder")
	_check(f.session.advance_online_ms(4500), "online completes")
	_check(f.session.snapshot().sigils["kim"].stones.serialize() == "1", "cycle output")
	for duration: int in [300_000, 3_600_000, 28_800_000, 28_801_000]:
		var before := f.session.snapshot().sigils["kim"].stones
		var capped := mini(duration, LinhAnSession.OFFLINE_LIMIT_MS)
		@warning_ignore("integer_division")
		var expected := before.add(BigDecimal.parse(str(capped * 3 / 20000)))
		_check(f.session.simulate_offline_ms(duration), "simulate offline " + str(duration))
		_check(f.committed().state.sigils["kim"].stones.compare(expected) == 0, "correct capped offline")
		_check(f.committed().saved_utc_ms == f.clock.wall, "durable real UTC boundary")
		var fresh := LinhAnQaSession.new(f.config, SessionClock.new(f.clock),
			LinhAnQaStore.new(f.config, f.directory))
		_check(fresh.start(), "restart QA")
		_check(fresh.snapshot().sigils["kim"].stones.compare(expected) == 0, "no duplicate offline")
		f.session = fresh
	var before := f.encoded()
	_check(not f.session.advance_online_ms(0), "reject zero advance")
	_check(not f.session.simulate_offline_ms(-1), "reject negative offline")
	_check(f.encoded() == before, "invalid time no commit")
	_check(f.cleanup(), "clean test root")
	return true


func _atomicity() -> bool:
	var f := LinhAnQaFixture.new()
	_check(f.session.start(), "start")
	_check(f.session.set_essence("10"), "known durable state")
	var before := f.encoded()
	for fault: String in ["write", LinhAnStore.BACKUP, LinhAnStore.PRIMARY]:
		f.store.fault = fault
		f.clock.ticks += 15000
		_check(not f.session.set_essence("25"), "failed QA edit " + fault)
		_check(f.session.snapshot().essence.serialize() == "10", "live unchanged")
		_check(f.session.snapshot().sigils["kim"].stones.serialize() == "0", "elapsed staged only")
		_check(f.encoded() == before, "durable unchanged")
	f.store.fault = ""
	_check(f.session.set_essence("25"), "retry after failure")
	_check(f.session.snapshot().sigils["kim"].stones.serialize() == "6", "foreground retained once")
	_check(f.session.snapshot().sigils["kim"].phase_units == 15000, "foreground carry")
	before = f.encoded()
	f.store.fault = "write"
	_check(not f.session.simulate_offline_ms(300000), "offline failed commit")
	_check(f.encoded() == before, "offline failure durable unchanged")
	_check(f.session.snapshot().sigils["kim"].stones.serialize() == "6", "offline failure live unchanged")
	_check(not f.session.reset_qa(), "failed reset no publish")
	_check(f.encoded() == before, "failed reset durable unchanged")
	f.store.fault = ""
	_check(f.session.simulate_offline_ms(300000), "retry offline")
	_check(f.session.snapshot().sigils["kim"].stones.serialize() == "51", "offline retry once")
	_check(f.session.suspend(), "normal pause")
	_check(not f.session.set_essence("999"), "cannot QA edit paused state")
	_check(f.session.resume(), "normal resume")
	_check(f.cleanup(), "clean test root")
	return true


func _presets_reset() -> bool:
	var f := LinhAnQaFixture.new()
	_check(f.session.start(), "start")
	_check(f.session.set_essence("100000000000000000"), "high balance")
	_check(f.session.set_progress("kim", 60, 1), "high existing progression")
	_check(f.session.open_all_sigils(), "preset opens prefix")
	_check(f.session.snapshot().sigils["kim"].level == 60, "preset preserves existing level")
	_check(f.session.snapshot().sigils["thoi_khong"].level == 1, "all open")
	_check(f.session.prepare_kim_ascension(), "prepare Kim ascension")
	_check(f.session.snapshot().sigils["kim"].level == 75, "Kim current cap")
	_check(f.session.ascend("kim"), "ordinary ascend via normal session")
	_check(f.session.snapshot().sigils["kim"].ascensions == 2, "same QA save game state")
	_check(f.session.set_focus("moc") and f.session.set_progress("moc", 25, 0)
		and f.session.set_progress("thuy", 25, 0) and f.session.snapshot().total_tiers(f.config) == 1
		and f.session.snapshot().focused_id == "moc", "GM edit recalculates tiers and keeps focus")
	_check(f.session.reset_qa(), "fresh QA reset")
	var state := f.committed().state
	_check(state.focused_id == "kim" and state.total_tiers(f.config) == 0, "GM reset focus and tiers")
	_check(state.essence.serialize() == "10" and state.sigils["kim"].level == 1, "fresh initial")
	_check(state.sigils["thoi_khong"].level == 0 and state.sigils["kim"].ascensions == 0,
		"reset all progression")
	_check(state.is_valid(f.config), "reset validates")
	_check(f.cleanup(), "clean test root")
	return true


func _progression() -> bool:
	var f := LinhAnQaFixture.new()
	if not f.session.start() or not f.session.set_essence("1000000"):
		return false
	for action: String in ["level", "ascensions", "prepare", "open", "reset"]:
		if not f.session.set_progress("kim", 50, 1) or not f.session.unlock("moc", 1):
			return false
		for i in 4:
			if not f.session.claim("kim", i + 1):
				return false
		_check(f.session.set_stones("kim", "1000") and f.session.advance_online_ms(1234)
			and f.session.simulate_offline_ms(12345), "wallet and time preserve progress")
		var before := f.committed().state
		_check(before.broken_seals == 1 and before.sigils.kim.claimed == 4, "QA counters persisted")
		match action:
			"level": _check(f.session.set_progress("kim", 1, 0), "lower level")
			"ascensions": _check(f.session.set_progress("kim", 50, 0), "lower ascensions")
			"prepare": _check(f.session.prepare_kim_ascension(), "preset at cap")
			"open": _check(f.session.open_all_sigils(), "open all with partial seal")
			"reset": _check(f.session.reset_qa(), "reset mid-progress")
		var saved := f.committed().state
		_check(saved.is_valid(f.config) and saved.broken_seals == 0
			and saved.sigils.kim.claimed == (4 if action == "open" else 0),
			"valid schema 3 after " + action + ", preserve claims for untouched rows")
		if not f.session.reset_qa() or not f.session.set_essence("1000000"):
			return false
	return f.cleanup()
