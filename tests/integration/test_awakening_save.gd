extends RefCounted

const ACTION := AwakeningQuote.Action
const CODE := ProgressionResult.Code
var _catalog: ConfigCatalog
var _codec: SaveCodec
var _legacy: SaveCodec
var _directory: String
var _now := 100
var _failures := PackedStringArray()


func run(directory: String) -> PackedStringArray:
	_directory = directory
	var v16 := ConfigService.new().load_catalog()
	_catalog = ConfigService.new().load_catalog("res://data", true)
	_legacy = SaveCodec.new(v16, GameBootstrap.create_pricing(v16))
	_codec = SaveCodec.new(_catalog, GameBootstrap.create_pricing(_catalog))
	_check(GameBootstrap.ENABLE_AWAKENING and not v16.awakening_enabled, "Actual boot enables MVP2; explicit V16 catalog stays v1")
	var old := GameBootstrap.create_state(v16)
	old.rebirth_count = 7
	old.runes.blood.phase = 0.375
	old.runes.blood.power = BigNumber.parse("3e400")
	old.runes.blood.mastery = BigNumber.parse("1e309")
	old.soul_upgrades.speed = 2
	old.economy.soul_shards = BigNumber.parse("32")
	old.economy.essence = BigNumber.parse("5e66")
	old.buy_mode = "x10"
	old.reduced_motion = true
	old.resonance_links = ["time_void", "blood_flame"]
	var text := _legacy.encode(old, _now, 0.125)
	_migration(text, old)
	_malformed(text)
	_backup(text)
	_transactions()
	_cleanup()
	return _failures


func _migration(text: String, old: GameState) -> void:
	var v0 := _codec.decode(FileAccess.get_file_as_string("res://tests/fixtures/saves/v0.json"))
	_check(v0.migrated and v0.state.awakening.ts == 0 and v0.state.runes.size() == 10
		and v0.state.runes.blood.phase == 0.25 and v0.remainder == 0.0, "v0 through all migrations")
	var migrated := _codec.decode(text)
	var state := migrated.state
	var build := state.awakening
	_check(migrated.migrated and build.ts == 0 and build.legacy_pairs == old.resonance_links
		and build.diagnostics.is_empty(), "Only configured legacy permissions")
	var snapshot := state.snapshot()
	snapshot.erase("awakening")
	snapshot.erase("singularity")
	# v6 adds Purification only to enabled saves. Assert the migrated chain is
	# empty before excluding it from the comparison of all original v1 fields.
	var purification: Dictionary = snapshot.get("purification", {})
	var empty := PurificationState.new().snapshot()
	_check(purification == empty, "v1 to v6 initializes all Purification tiers and Origin Energy to zero")
	snapshot.erase("purification")
	_check(snapshot == old.snapshot() and state.buy_mode == old.buy_mode and migrated.remainder == 0.125
		and migrated.saved_at_unix == _now, "Preserve all v1 metadata, phases and balances")
	var v2 := _codec.encode(state, _now, migrated.remainder)
	_check(_legacy.decode(v2).code == SaveResult.Code.FUTURE_VERSION, "Disabled boot cannot downgrade v2")
	var second := _codec.decode(v2)
	_check(not second.migrated and second.state.snapshot() == state.snapshot(), "Idempotent migration")
	for rune: RuneState in state.runes.values():
		rune.unlocked = true
	var runtime := GameBootstrap.create_runtime(_catalog, state)
	_check(runtime.resonance_bonuses().active.is_empty(), "No lifetime bypass")
	build.ts = 1
	_check(runtime.resonance_bonuses().active == ["blood_flame"], "Per-pair gate on legacy")
	build.ts = 7
	_check(runtime.resonance_bonuses().exponent == 0.03, "No charge to restore legacy")
	build.reset_lower_cycle(state.resonance_links)
	_check(build.legacy_pairs == old.resonance_links and runtime.resonance_bonuses().active.is_empty(),
		"Legacy retained but gated after lower reset")


func _malformed(text: String) -> void:
	var row: Dictionary = JSON.parse_string(text)
	for payload: Variant in [null, "blood_flame", 3, {"bad": -1.25}, "x,]abc",
			["unknown", 4, "time_void", "time_void", "light_nature", "shadow_soul"]]:
		row.resonance_links = payload
		var migrated := _codec.decode(JSON.stringify(row, "", true, true))
		var build := migrated.state.awakening
		var expected := ["time_void", "light_nature"] if payload is Array else []
		_check(build.legacy_pairs == expected and migrated.state.resonance_links == expected
			and not build.diagnostics.is_empty(), "Reject invalid legacy entitlements")
		var restored := _codec.decode(_codec.encode(migrated.state, _now, 0.125))
		_check(restored.state != null and not restored.migrated and
			restored.state.awakening.legacy_payload == JSON.stringify(payload, "", true, true), "Preserve legacy payload")
	var huge := text.replace('["time_void","blood_flame"]', '[9007199254740993,"time_void"]')
	var recovered := _codec.decode(huge)
	_check(recovered.state.awakening.legacy_payload == '[9007199254740993,"time_void"]',
		"Malformed numbers must not be rounded in diagnostics")
	var valid := _codec.encode(_codec.decode(text).state, _now, 0.125)
	var invalid := {"ts": 8, "ranks": {"blood": 6}, "purchased_pairs": ["time_void"],
		"selected": "ngung_hon", "slots": ["blood", "blood"], "purchased_forms": ["unknown"],
		"legacy_pairs": ["unknown"], "revision": -1}
	for field: String in invalid:
		var raw: Dictionary = JSON.parse_string(valid)
		raw.awakening[field] = invalid[field]
		_check(_codec.decode(JSON.stringify(raw)).code == SaveResult.Code.CORRUPT, "Reject v2 " + field)


func _backup(text: String) -> void:
	_write(SaveService.MAIN, text)
	var game := _boot()
	_check(_read(SaveService.MAIN) == text, "Read never overwrites original")
	_check(game.save_game() == SaveResult.Code.SAVED and _read(SaveService.BACKUP) == text
		and not _codec.decode(_read(SaveService.MAIN)).migrated, "Original v1 backup is byte-identical")
	game.free()
	var saves := SaveService.new(_codec, _directory)
	_write(SaveService.MAIN, "{")
	_check(saves.load_game().code == SaveResult.Code.RECOVERED_BACKUP, "Recover legacy backup")
	_write(SaveService.TEMP, JSON.stringify({"schema_version": SaveCodec.SCHEMA_VERSION + 1}))
	_check(saves.load_game().code == SaveResult.Code.FUTURE_VERSION
		and saves.save_game(GameBootstrap.create_state(_catalog), 1, 0.0) == SaveResult.Code.UNAVAILABLE
		and _read(SaveService.BACKUP) == text, "Never overwrite newer schema")
	_cleanup()


func _transactions() -> void:
	var state := GameBootstrap.create_state(_catalog)
	state.rebirth_count = 12
	state.awakening.ts = 8
	state.awakening.purchased_forms = ["luan_chuyen"]
	state.awakening.selected = "luan_chuyen"
	state.awakening.slots = _catalog.awakening.forms.luan_chuyen.slots.duplicate()
	state.awakening.purchased_pairs = ["frost_storm"]
	state.resonance_links = ["frost_storm", "blood_flame"]
	state.economy.soul_shards = BigNumber.parse("32")
	state.economy.essence = BigNumber.parse("1e260")
	for rune: RuneState in state.runes.values():
		rune.unlocked = true
		rune.ascension = 4
		rune.phase = 0.99
	_write(SaveService.MAIN, _codec.encode(state, _now, 0.125))
	var game := _boot()
	var rank := game.preview_awakening(ACTION.RANK, "blood")
	var reset := game.preview_rebirth()
	var events: Array[int] = []
	game.state_changed.connect(func() -> void: events.append(1))
	_write(SaveService.TEMP, "external")
	_check(game.confirm_awakening(rank).error_code == CODE.SAVE_FAILED and
		game.rebirth(reset).error_code == CODE.SAVE_FAILED and game.snapshot() == state.snapshot()
		and events.is_empty(), "Failed save rolls back payment, reset, revision and events")
	DirAccess.remove_absolute(_directory.path_join(SaveService.TEMP))
	_check(game.confirm_awakening(rank).ok and game.rebirth(reset).error_code == CODE.STALE_QUOTE
		and events.size() == 1, "Retry once and invalidate earlier reset")
	game.free()
	_parity(rank)


func _parity(rank: AwakeningQuote) -> void:
	var saved := _codec.decode(_read(SaveService.MAIN))
	var online := GameBootstrap.create_runtime(_catalog, saved.state, saved.remainder)
	_check(online.resonance_bonuses().speed("frost", 1.0) == 2.2, "Speed stacking")
	online.advance(1.0)
	_check(saved.state.runes.blood.power.compare(BigNumber.parse("575.0875")) == 0, "Gain x3 x1.05 once")
	_now += 1
	var game := _boot()
	_check(game.is_catching_up() and not game.preview_rebirth().ok and not game.confirm_awakening(rank).ok,
		"Offline command lock")
	game._process(0.0)
	_check(game.snapshot() == online.snapshot() and game.cycle_presentation_remainder() == 0.125
		and game.preview_rebirth().ok, "Offline parity with ready reset and no auto payout")
	_check(game.confirm_awakening(rank).error_code == CODE.STALE_QUOTE, "No replay after reload")
	var reset := game.preview_rebirth()
	_check(game.rebirth(reset).ok, "Commit persisted reset")
	game.free()
	game = _boot()
	var after := game.snapshot()
	_check(not game.rebirth(reset).ok and not game.confirm_awakening(rank).ok
		and after.awakening.ts == 9 and after.rebirth_count == 13 and after.awakening.ranks.blood == 1
		and after.awakening.slots == saved.state.awakening.slots and after.resonance_links == saved.state.resonance_links
		and after.runes.blood.mastery == saved.state.runes.blood.mastery.serialize()
		and after.economy.soul_shards == BigNumber.parse("32").serialize(), "Exactly one rank and payout across reload")
	game.free()


func _boot() -> GameManagerNode:
	var game := GameManagerNode.new()
	var status := GameBootstrap.start_from_storage(game, _catalog, _directory, func() -> int: return _now)
	_check(status == SaveResult.Code.LOADED, "Load through bootstrap")
	return game


func _write(name: String, value: String) -> void:
	var file := FileAccess.open(_directory.path_join(name), FileAccess.WRITE)
	file.store_string(value)
	file.close()


func _read(name: String) -> String:
	return FileAccess.get_file_as_string(_directory.path_join(name))


func _cleanup() -> void:
	for name: String in [SaveService.MAIN, SaveService.TEMP, SaveService.BACKUP]:
		var path := _directory.path_join(name)
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)


func _check(ok: bool, label: String) -> void:
	if not ok:
		_failures.append("Awakening save: " + label)
