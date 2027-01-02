class_name SessionUITests
extends SaveFixture

## F4/F5 exact session + main tests, using only isolated test save directories.
func run(assertion: Callable) -> bool:
	check = assertion
	return _quotes_receipt() and _recovery() and cleanup()


func _quotes_receipt() -> bool:
	var initial := player()
	initial.essence = BigDecimal.parse("100000")
	initial.sigils.kim.stones = BigDecimal.parse("100")
	if not seed_save(initial):
		return false
	var before := bytes()
	var game := session()
	clock.wall += 12345
	store.fault = LinhAnStore.PRIMARY
	check.call(not game.start() and game.take_offline_result() == null and bytes() == before,
		"F4 failed start receipt hidden")
	store.fault = ""
	if not game.start():
		return false
	var receipt := game.take_offline_result()
	check.call(receipt != null and receipt.elapsed_ms == 12345 		and receipt.stones.kim.serialize() == "1", "F4 durable start receipt")
	check.call(committed().state.sigils.kim.stones.serialize() == "101" 		and committed().saved_utc_ms == clock.wall, "F4 receipt matches persisted credit")
	check.call(game.take_offline_result() == null, "F4 receipt consumed once")
	var state_before := encode(game.snapshot())
	before = bytes()
	var writes := store.writes
	var upgrade := game.quote("upgrade", "kim", 1)
	var exchange := game.quote("exchange", "kim")
	var unlock := game.quote("unlock", "moc")
	check.call(upgrade != null and exchange != null and unlock != null, "F4 session quotes available")
	check.call(game.quote("exchange_all") != null, "F4 quote all available")
	check.call(game.quote("ascend", "kim") == null, "F4 invalid ascend quote absent")
	check.call(encode(game.snapshot()) == state_before and before == bytes() and writes == store.writes,
		"F4 quotes never mutate wallet or disk")
	if not game.suspend():
		return false
	before = bytes()
	clock.wall += 10000
	store.fault = "write"
	check.call(not game.resume() and game.take_offline_result() == null and bytes() == before
		and game.paused, "F4 failed resume receipt hidden")
	store.fault = ""
	check.call(game.resume(), "F4 retry durable")
	receipt = game.take_offline_result()
	check.call(receipt != null and receipt.stones.kim.serialize() == "2" 		and committed().state.sigils.kim.stones.serialize() == "103", "F4 resume retry receipt once")
	check.call(game.resume() and game.take_offline_result() == null, "F4 duplicate resume no receipt")
	return true


func _recovery() -> bool:
	# Both committed slots invalid. Main must not create a new game.
	var primary_path := path.path_join(LinhAnStore.PRIMARY)
	var backup_path := path.path_join(LinhAnStore.BACKUP)
	var primary := bytes()
	var backup := bytes(LinhAnStore.BACKUP)
	var file := FileAccess.open(primary_path, FileAccess.WRITE)
	file.store_string("corrupt primary")
	file.close()
	file = FileAccess.open(backup_path, FileAccess.WRITE)
	file.store_string("corrupt backup")
	file.close()
	var corrupted := bytes()
	var tree := Engine.get_main_loop() as SceneTree
	var main := preload("res://scenes/main.tscn").instantiate()
	main.time_source = clock
	main.save_root = directory
	main.store_override = store
	tree.root.add_child(main)
	check.call(main._recovering and main.status.visible and main.view == null, "F5 corrupt save recovery screen")
	main._handle_back()
	check.call(main._recovering and main.status.visible, "F5 Back blocked during recovery")
	main._retry()
	check.call(main._recovering and bytes() == corrupted, "F5 retry corrupt cannot overwrite")
	# Restore fixture externally, then retry via the same supported UI flow.
	file = FileAccess.open(primary_path, FileAccess.WRITE)
	file.store_buffer(primary)
	file.close()
	file = FileAccess.open(backup_path, FileAccess.WRITE)
	file.store_buffer(backup)
	file.close()
	main._retry()
	check.call(not main._recovering and main.view != null and main.session.snapshot() != null,
		"F5 recovery retry opens restored fixture")
	if main._waiting_offline:
		main._acknowledge_offline()
	store.fault = "write"
	check.call(not main._intent("upgrade", "kim", 1) and main.view._save_warning.visible,
		"F5 write failure warning")
	check.call(not main._intent("mode", "", main.session.buy_mode()) and main.view._save_warning.visible,
		"F5 no-op does not clear save warning")
	store.fault = ""
	check.call(main._intent("mode", "", 10) and not main.view._save_warning.visible,
		"F5 successful durable write clears warning")
	check.call(committed().state.buy_mode == 10, "F4 UI mode persists in actual save")
	main.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	clock.wall += 60000
	store.fault = "write"
	var committed_before := bytes()
	main.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	check.call(main._recovering and main.session.paused and bytes() == committed_before,
		"F5 resume failure recovery blocks and preserves bytes")
	store.fault = ""
	main._retry()
	check.call(not main._recovering and main._waiting_offline and main.status.visible,
		"F5 resume retry presents durable offline receipt")
	var gained: String = main.session.snapshot().sigils.kim.stones.serialize()
	main._handle_back()
	check.call(main._waiting_offline and main.status.visible, "F4 Back cannot dismiss offline popup")
	main._acknowledge_offline()
	check.call(not main._waiting_offline and not main.status.visible 		and main.session.snapshot().sigils.kim.stones.serialize() == gained,
		"F4 acknowledge does not award twice")
	main.free()
	return true
