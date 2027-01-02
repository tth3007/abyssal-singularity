class_name OfflineTests
extends SaveFixture

const Ref := preload("res://tests/linh_an/reference.gd")


func run(assertion: Callable) -> bool:
	check = assertion
	return _parity() and _vectors() and _boundaries() and _failure() and _checkpoints() and _main() and cleanup()


func _parity() -> bool:
	var initial := player()
	initial.essence = BigDecimal.parse("123456789987654321123456789.5")
	initial.keep = false
	for id in initial.sigils:
		var row := initial.sigils[id]
		row.level = 50
		row.phase_units = 9123
		row.stones = BigDecimal.parse("922337203685477580900")
	for seconds: int in [1, 9, 10, 89, 3600, 28800, 28801, 999999]:
		if not seed_save(initial):
			return false
		var online := LinhAnGame.new(config)
		online.state = initial.snapshot(config)
		online.advance_ms(333)
		online.advance_ms(mini(seconds, 28800) * 1000 - 333)
		clock.wall += seconds * 1000
		var offline := session()
		check.call(offline.start() and encode(offline.snapshot()) == encode(online.state),
			"parity 9 sigils %d s" % seconds)
		var saved := committed()
		check.call(saved.saved_utc_ms == clock.wall and encode(saved.state) == encode(online.state),
			"immediate durable credit %d s" % seconds)
		var restart := session()
		check.call(restart.start() and encode(restart.snapshot()) == encode(online.state),
			"no replay %d s" % seconds)
	return true


func _vectors() -> bool:
	for sample: Dictionary in Ref.OFFLINE:
		var initial := player()
		for id in initial.sigils:
			initial.sigils[id].level = 1
		initial.focused_id = "moc" if sample.an == "kim" else "kim"
		var row := initial.sigils[sample.an]
		row.phase_units = sample.phase_s * 2000
		row.level = sample.level
		if not seed_save(initial):
			return false
		clock.wall += sample.elapsed_s * 1000
		if not session().start():
			return false
		var after := committed().state.sigils[sample.an]
		check.call(after.phase_units == sample.phase_after_s * 2000 \
			and after.stones.serialize() == str(sample.stones), "offline vector " + str(sample))
	return true


func _boundaries() -> bool:
	var initial := player()
	initial.sigils.kim.phase_units = 19994
	if not seed_save(initial):
		return false
	clock.wall -= 1234567
	var game := session()
	check.call(game.start() and committed().saved_utc_ms == clock.wall \
		and encode(game.snapshot()) == encode(initial), "rollback resets UTC without credit")
	clock.wall += 1
	game = session()
	check.call(game.start() and committed().state.sigils.kim.phase_units == 19997, "1 ms after rollback")
	clock.wall += 1
	game = session()
	check.call(game.start() and committed().state.sigils.kim.phase_units == 0 \
		and committed().state.sigils.kim.stones.serialize() == "1", "exact boundary")
	clock.ticks += 28_800_123
	clock.wall -= 5000
	check.call(game.tick() and committed().state.sigils.kim.phase_units == 369 \
		and committed().state.sigils.kim.stones.serialize() == "4321", "online uncapped checkpoint")
	check.call(game.suspend(), "pause")
	clock.ticks += 888888
	clock.wall -= 42
	check.call(game.resume() and committed().saved_utc_ms == clock.wall \
		and game.snapshot().sigils.kim.phase_units == 369, "rollback on resume")
	return true


func _failure() -> bool:
	if not seed_save(player()):
		return false
	var before := bytes()
	clock.wall += 10001
	store.fault = LinhAnStore.PRIMARY
	var game := session()
	check.call(not game.start() and game.snapshot() == null and bytes() == before,
		"failed offline commit stays hidden")
	store.fault = ""
	check.call(game.start() and game.snapshot().sigils.kim.stones.serialize() == "1", "restart once")
	check.call(game.suspend(), "pause before failure")
	before = bytes()
	clock.wall += 10000
	store.fault = "write"
	check.call(not game.resume() and game.paused and game.snapshot().sigils.kim.stones.serialize() == "1" \
		and bytes() == before and not game.upgrade("kim"), "resume failure stays paused")
	store.fault = ""
	check.call(game.resume() and game.resume() and committed().state.sigils.kim.stones.serialize() == "3",
		"resume retry credits once")
	return true


func _checkpoints() -> bool:
	if not seed_save(player()):
		return false
	var game := session()
	if not game.start():
		return false
	var writes := store.writes
	for frame in 60:
		clock.ticks += 16
		if not game.tick():
			return false
	check.call(store.writes == writes, "no per-frame writes")
	clock.ticks += 29040
	store.fault = "write"
	check.call(not game.tick() and not game.error.is_empty(), "checkpoint I/O failure")
	clock.ticks += 1
	check.call(game.tick() and store.writes == writes + 1, "bounded checkpoint retries")
	check.call(not game.suspend() and game.paused, "failed pause stops foreground")
	clock.wall += 9999
	clock.ticks += 9999
	store.fault = ""
	check.call(game.resume() and committed().state.sigils.kim.stones.serialize() == "6" \
		and committed().state.sigils.kim.phase_units == 0, "pause retry includes unsaved foreground once")
	return true


func _main() -> bool:
	if not seed_save(player()):
		return false
	var tree := Engine.get_main_loop() as SceneTree
	var main := preload("res://scenes/main.tscn").instantiate()
	main.save_root = directory
	main.time_source = clock
	tree.root.add_child(main)
	var game: LinhAnSession = main.session
	var before := bytes()
	clock.wall += 700000
	clock.ticks += 9999
	main._process(12.5)
	check.call(game.snapshot().sigils.kim.phase_units == 9997 and bytes() == before,
		"main monotonic only, no frame save")
	clock.ticks += 1
	main.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	check.call(committed().state.sigils.kim.stones.serialize() == "1", "pause drains foreground")
	clock.wall += 10005
	main.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	main._process(999.0)
	main.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	check.call(committed().state.sigils.kim.stones.serialize() == "3" \
		and committed().state.sigils.kim.phase_units == 15, "deep sleep without ticks")
	main.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	clock.ticks += 60000
	clock.wall += 10000
	main.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	main.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	clock.ticks += 17
	main._process(0.0)
	main.free()
	var row := committed().state.sigils.kim
	check.call(row.stones.serialize() == "4" and row.phase_units == 10066,
		"resume resets monotonic anchor, exit persists")
	return true
