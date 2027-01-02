class_name StoreTests
extends SaveFixture

const PRIMARY := LinhAnStore.PRIMARY
const BACKUP := LinhAnStore.BACKUP


func run(assertion: Callable) -> bool:
	check = assertion
	return _schema() and _profiles() and _interruptions() and _corruption() and cleanup()


func _schema() -> bool:
	var original := player()
	var huge := "1234567890".repeat(20)
	original.essence = BigDecimal.parse(huge + ".5")
	original.sigils.kim.stones = BigDecimal.parse(huge)
	original.sigils.kim.phase_units = 19999
	original.buy_mode = LinhAnState.BUY_MAX
	var text := encode(original)
	var decoded := LinhAnSave.decode(config, "real", text)
	check.call(decoded.saved_utc_ms == clock.wall and decoded.state.essence.serialize() == huge + ".5" \
		and decoded.state.sigils.kim.stones.serialize() == huge, "exact save amounts")
	check.call(text.contains('"language":"vi"') and encode(decoded.state) == text, "VI schema 3")
	check.call(LinhAnSave.decode(config, "qa", text) == null, "foreign profile")
	for pair: Array in [
		['"schema_version":3', '"schema_version":4'], ['"schema_version":3', '"schema_version":true'],
		['"schema_version":3', '"schema_version":1.0'], ['"language":"vi"', '"language":"en"'],
		['"focused_id":"kim",', ''], ['"focused_id":"kim"', '"focused_id":false'],
		['"focused_id":"kim"', '"focused_id":"moc"'], ['"focused_id":"kim"', '"focused_id":"alien"'],
		['"focused_id":"kim"', '"focused_id":"kim","focused_id":"kim"'],
		['"phase_units":19999', '"phase_units":1,"phase_units":19999'],
		['"phase_units":19999,', ''], ['"phase_units":19999', '"phase_units":false'],
		['"phase_units":19999', '"phase_ms":9999'], ['"phase_units":19999', '"phase_units":19999.0'],
		['"keep":true', '"keep":1'], ['"keep":true,', ''], ['"keep":true', '"keep":true,"x":0'],
		['"percent":50', '"percent":51'], ['"percent":50', '"percent":50,"percent":50'],
		['"buy_mode":-1', '"buy_mode":0'], ['"buy_mode":-1', '"buy_mode":"1"'],
		[str(clock.wall), "-1"], [str(clock.wall), "99999999999999999999"], [str(clock.wall), "1.5"],
		['"' + huge + '.5"', '1'], [huge + ".5", "1.25"], [huge + ".5", "02"],
		['"' + huge + '"', '"1.5"'], ['"' + huge + '"', '1'],
		['"kim"', '"alien"'], ['"moc"', '"kim"'], ['"level":1', '"level":51'],
		['"level":1', '"level":-1'], ['"level":1', '"level":true'], ['"level":1', '"level":1.5'],
		['"ascensions":0', '"ascensions":1'], ['"ascensions":0', '"ascensions":11'],
		['"unlocked":true', '"unlocked":false'], ['"unlocked":false', '"unlocked":1'],
		['"phase_units":19999', '"phase_units":20000'], ['"phase_units":19999', '"phase_units":-1'],
		['"phase_units":19999', '"phase_units":0.001'], ['"phase_units":0', '"phase_units":1']
	]:
		var invalid := text.replace(pair[0], pair[1])
		check.call(invalid != text and LinhAnSave.decode(config, "real", invalid) == null,
			"reject " + pair[1])
	original.sigils.thuy.level = 1
	check.call(encode(original).is_empty(), "no skipped unlock")
	return true


func _profiles() -> bool:
	var qa := LinhAnStore.new(config, true, directory)
	check.call(store.read() == null and store.error.is_empty(), "fresh real")
	check.call(store.write(player(), clock.wall), "create real")
	var before := bytes()
	check.call(qa.read() == null and qa.error.is_empty(), "fresh QA")
	var other := player()
	other.essence = BigDecimal.parse("900719925474099312345.5")
	check.call(qa.write(other, clock.wall) and qa.read().state.essence.compare(other.essence) == 0,
		"QA reload")
	check.call(bytes() == before and store.read().state.essence.serialize() == "10", "real untouched")
	var blocked := LinhAnStore.new(config, false, path.path_join(PRIMARY))
	check.call(blocked.read() == null and not blocked.error.is_empty() \
		and not blocked.write(other, clock.wall), "inaccessible directory is not fresh")
	return true


func _interruptions() -> bool:
	var before := bytes()
	var next := player()
	next.essence = BigDecimal.parse("123456789123456789.5")
	for point: String in ["write", "truncate", BACKUP, PRIMARY]:
		store.fault = point
		check.call(not store.write(next, clock.wall) and not store.error.is_empty(), "fail " + point)
		check.call(bytes() == before and committed().state.essence.serialize() == "10",
			"restart before publish " + point)
	store.fault = ""
	check.call(bytes(BACKUP) == before, "backup verified before publish")
	# Simulate a gap during replacement. The uncommitted temporary file must lose.
	if DirAccess.remove_absolute(path.path_join(PRIMARY)) != OK:
		return false
	check.call(store.read().state.essence.serialize() == "10" and store.recovered, "backup in gap")
	var stale := LinhAnStore.new(config, false, directory)
	stale.read()
	check.call(store.write(next, clock.wall) and bytes(BACKUP) == before, "publish from backup")
	check.call(not stale.write(player(), clock.wall) and committed().state.essence.compare(next.essence) == 0,
		"stale writer blocked after commit")
	return true


func _corruption() -> bool:
	var good := bytes(BACKUP)
	if not store._write_file(PRIMARY, ""):
		return false
	check.call(store.read() != null and store.recovered, "empty primary falls back")
	var payload := encode(player()).replace('"level":1', '"level":999')
	if not store._write_file(PRIMARY, payload + "\n" + payload.sha256_text()):
		return false
	check.call(store.read().state.essence.serialize() == "10" and store.recovered, "invalid domain fallback")
	check.call(store.write(player(), clock.wall) and bytes(BACKUP) == good, "never back up corruption")
	var damaged := bytes().get_string_from_ascii().replace('"10"', '"20"')
	if not store._write_file(PRIMARY, damaged):
		return false
	check.call(store.read() != null and store.recovered, "valid-looking bit flip")
	if not store._write_file(BACKUP, "broken"):
		return false
	var before := bytes()
	var previous := bytes(BACKUP)
	var game := session()
	check.call(not game.start() and game.snapshot() == null and not game.error.is_empty(), "closed")
	check.call(not store.write(player(), clock.wall) and bytes() == before and bytes(BACKUP) == previous,
		"never overwrite two invalid files")
	return true
