class_name ProgressionTests
extends SaveFixture

const PRIMARY := LinhAnStore.PRIMARY
const BACKUP := LinhAnStore.BACKUP


func run(assertion: Callable) -> bool:
	check = assertion
	return _schema() and _migration() and _transactions() and cleanup()


func _schema() -> bool:
	var original := player()
	original.broken_seals = 2
	original.sigils.kim.level = 100
	original.sigils.kim.ascensions = 2
	original.sigils.kim.claimed = 6
	original.sigils.kim.phase_ms = 9999
	var payload := encode(original)
	var decoded := LinhAnSave.decode(config, "real", payload)
	check.call(decoded != null and decoded.state.broken_seals == 2
		and decoded.state.sigils.kim.claimed == 6 and encode(decoded.state) == payload
		and encode(original.snapshot(config)) == payload, "schema 2 snapshot and canonical round trip")
	for pair: Array in [
		['"broken_seals":2,', ''], ['"broken_seals":2', '"broken_seals":2,"broken_seals":2'],
		['"claimed":6,', ''], ['"claimed":6', '"claimed":6,"claimed":6'],
		['"claimed":0', '"claimed":1'], ['"schema_version":2', '"schema_version":1']
	]:
		var invalid := payload.replace(pair[0], pair[1])
		check.call(invalid != payload and LinhAnSave.decode(config, "real", invalid) == null,
			"reject missing, duplicate, locked or mixed schema field " + pair[0])
	for key: String in ['"broken_seals":2', '"claimed":6']:
		for value: String in ["-1", "7", "true", "null", '"1"', "0.5", "1.0", "1e40"]:
			var invalid := payload.replace(key, key.left(-1) + value)
			check.call(LinhAnSave.decode(config, "real", invalid) == null, "reject " + key + value)
	check.call(LinhAnSave.decode(config, "real", payload.replace('"broken_seals":2',
		'"broken_seals":3')) == null, "third seal cannot persist")
	original.sigils.kim.level = 50
	original.sigils.kim.ascensions = 0
	original.sigils.kim.claimed = 3
	payload = encode(original)
	check.call(LinhAnSave.decode(config, "real", payload.replace('"claimed":3', '"claimed":4'))
		== null, "unearned ascension claim")
	for row: LinhAnState.Sigil in original.sigils.values():
		if row.level == 0:
			row.level = 1
	check.call(encode(original).is_empty(), "no seals when all nine open")
	return true


## Independent R4 writer fixture, including values that cannot pass through float.
func _legacy() -> String:
	var rows := {}
	for definition in config.sigils:
		rows[definition.id] = {"unlocked": false, "level": 0, "ascensions": 0,
			"phase_ms": 0, "stones": "0"}
	rows.kim = {"unlocked": true, "level": 69, "ascensions": 1,
		"phase_ms": 9999, "stones": "900719925474099312345"}
	rows.moc = {"unlocked": true, "level": 25, "ascensions": 0,
		"phase_ms": 1234, "stones": "37"}
	return JSON.stringify({"schema_version": 1, "profile": "real", "saved_utc_ms": clock.wall,
		"language": "vi", "essence": "900719925474099312345.5", "percent": 25,
		"keep": false, "buy_mode": -1, "sigils": rows})


func _migration() -> bool:
	var legacy := _legacy()
	var file := legacy + "\n" + legacy.sha256_text()
	for pair: Array in [
		['"level":69', '"level":69.0'], ['"level":69', '"level":69,"level":69'],
		['"profile":"real"', '"profile":"qa"'], ['"ascensions":1', '"ascensions":0'],
		['"buy_mode":-1', '"buy_mode":-1,"extra":false'], ['"phase_ms":9999', '"phase_ms":10000'],
		['"schema_version":1', '"schema_version":2']
	]:
		var invalid := legacy.replace(pair[0], pair[1])
		check.call(invalid != legacy and LinhAnSave.decode(config, "real", invalid) == null,
			"legacy must validate before migration " + pair[1])
	if store.read() != null or not store._write_file(PRIMARY, file):
		return false
	var old := store.read()
	if old == null:
		return false
	var migrated := encode(old.state)
	check.call(old.saved_utc_ms == clock.wall and old.state.broken_seals == 0
		and migrated.replace('"broken_seals":0,', '').replace('"claimed":0,', '').replace(
		'"schema_version":2', '"schema_version":1') == legacy, "preserve all legacy fields")
	for fault: String in ["write", "truncate", BACKUP, PRIMARY]:
		store.fault = fault
		var attempt := session()
		check.call(not attempt.start() and attempt.snapshot() == null
			and attempt.take_offline_result() == null and bytes().get_string_from_ascii() == file,
			"migration failed safely " + fault)
	store.fault = ""
	var game := session()
	check.call(game.start() and committed().source_payload == migrated
		and bytes(BACKUP).get_string_from_ascii() == file, "migrate primary, keep byte-identical v1")
	if not store._write_file(PRIMARY, "corrupt"):
		return false
	clock.wall += 1
	game = session()
	store.fault = PRIMARY
	check.call(not game.start() and bytes(BACKUP).get_string_from_ascii() == file,
		"backup preserved on migration failure")
	store.fault = ""
	if not game.start():
		return false
	var receipt := game.take_offline_result()
	var current := committed()
	check.call(current.source_payload.contains('"schema_version":2')
		and current.saved_utc_ms == clock.wall and current.state.sigils.kim.phase_ms == 0
		and current.state.sigils.moc.phase_ms == 1235 and current.state.sigils.kim.claimed == 0
		and current.state.sigils.kim.stones.serialize() == "900719925474099312621"
		and receipt.elapsed_ms == 1 and receipt.stones.kim.serialize() == "276"
		and game.take_offline_result() == null, "backup v1 offline carry exactly once")
	check.call(game.claim("kim", 1) and not game.claim("kim", 1)
		and committed().state.sigils.kim.stones.serialize() == "900719925474099312631",
		"legacy earned reward claimable only once")
	return true


func _transactions() -> bool:
	var initial := player()
	initial.essence = BigDecimal.parse("40")
	initial.sigils.kim.level = 25
	initial.sigils.kim.phase_ms = 4599
	if not seed_save(initial):
		return false
	var game := session()
	if not game.start():
		return false
	var seal := game.quote("unlock", "moc")
	seal.cost._digits[0] = 0
	check.call(game.quote("unlock", "moc").cost.serialize() == "8", "preview cannot edit prices")
	var claim := game.quote("claim")
	var before := bytes()
	for fault: String in ["write", "truncate", BACKUP, PRIMARY]:
		store.fault = fault
		check.call(not game.unlock("moc", seal.seal) and not game.claim("kim", claim.milestone)
			and bytes() == before and encode(game.snapshot()) == encode(initial)
			and not game.save_error.is_empty(), "no partial charge or claim " + fault)
	store.fault = ""
	check.call(game.unlock("moc", seal.seal) and game.claim("kim", claim.milestone),
		"retry commits one seal and one reward")
	before = bytes()
	check.call(not game.unlock("moc", seal.seal) and not game.claim("kim", claim.milestone)
		and bytes() == before, "stale intents cannot spend next seal or claim next reward")
	game = session()
	if not game.start():
		return false
	var row := game.snapshot().sigils.kim
	check.call(row.claimed == 1 and row.stones.serialize() == "10" and row.phase_ms == 4599
		and game.snapshot().broken_seals == 1 and game.snapshot().essence.serialize() == "32"
		and not game.claim("kim", 1), "no replay on restart")
	check.call(game.suspend() and not game.claim("kim", 2) and not game.unlock("moc", 2)
		and game.quote("claim") == null, "paused transaction guards")
	clock.wall += 5401
	check.call(game.resume() and game.take_offline_result().stones.kim.serialize() == "50"
		and game.snapshot().broken_seals == 1 and game.snapshot().sigils.kim.claimed == 1,
		"resume production only")
	check.call(game.unlock("moc", 2), "seal two")
	before = bytes()
	store.fault = PRIMARY
	check.call(not game.unlock("moc", 3) and bytes() == before and game.snapshot().broken_seals == 2
		and game.snapshot().sigils.kim.stones.serialize() == "60", "final charge rolls back")
	store.fault = ""
	check.call(game.unlock("moc", 3) and game.claim("kim", 2) and not game.claim("kim", 2)
		and committed().state.sigils.kim.stones.serialize() == "150"
		and committed().state.sigils.moc.level == 1 and committed().state.broken_seals == 0,
		"final charge and next reward persisted")
	return true
