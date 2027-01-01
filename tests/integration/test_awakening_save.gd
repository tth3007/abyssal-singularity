extends RefCounted

const ACTION := AwakeningQuote.Action
const CODE := ProgressionResult.Code
var _catalog: ConfigCatalog
var _codec: SaveCodec
var _directory: String
var _now := 100
var _failures := PackedStringArray()


func run(directory: String) -> PackedStringArray:
	_directory = directory
	_catalog = ConfigService.new().load_catalog("res://data", true)
	_codec = SaveCodec.new(_catalog, GameBootstrap.create_pricing(_catalog))
	var state := GameBootstrap.create_state(_catalog)
	state.rebirth_count = 7
	state.runes.blood.phase = 0.375
	state.runes.blood.mastery = BigNumber.parse("1e309")
	state.soul_upgrades.speed = 2
	state.economy.soul_shards = BigNumber.parse("32")
	state.economy.essence = BigNumber.parse("5e66")
	state.buy_mode = "x10"
	state.reduced_motion = true
	var valid := _codec.encode(state, _now, 0.125)
	_malformed(valid)
	_backup(valid)
	_transactions()
	_cleanup()
	return _failures


func _malformed(valid: String) -> void:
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
		and _codec.decode(_read(SaveService.MAIN)).state != null, "Original V2 backup is byte-identical")
	game.free()
	var saves := SaveService.new(_codec, _directory)
	_write(SaveService.MAIN, "{")
	_check(saves.load_game().code == SaveResult.Code.RECOVERED_BACKUP, "Recover V2 backup")
	for wrong: String in [text.replace("core_v2", "core_v1"), '{"schema_version":6}',
			FileAccess.get_file_as_string("res://tests/fixtures/saves/v0.json")]:
		_write(SaveService.MAIN, wrong)
		_check(saves.load_game().code == SaveResult.Code.INCOMPATIBLE
			and saves.save_game(GameBootstrap.create_state(_catalog), 1, 0.0) == SaveResult.Code.UNAVAILABLE
			and _read(SaveService.MAIN) == wrong and _read(SaveService.BACKUP) == text,
			"Wrong rules/schema must block writes even with a valid V2 backup")
	_write(SaveService.MAIN, "{")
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
	state.economy.essence = BigNumber.parse("1e34")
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
		game.rebirth(reset).error_code == CODE.SAVE_FAILED and game._state.snapshot() == state.snapshot()
		and events.is_empty(), "Failed save rolls back payment, reset, revision and events")
	DirAccess.remove_absolute(_directory.path_join(SaveService.TEMP))
	_check(game.confirm_awakening(rank).ok and game.rebirth(reset).error_code == CODE.STALE_QUOTE
		and events.size() == 1, "Retry once and invalidate earlier reset")
	game.free()
	_parity(rank)


func _parity(rank: AwakeningQuote) -> void:
	var saved := _codec.decode(_read(SaveService.MAIN))
	var online := GameBootstrap.create_runtime(_catalog, saved.state, saved.remainder)
	_check(online.resonance_bonuses().speed("frost", 1.0) == 5.0 * 1.35, "Speed stacking")
	online.advance(1.0)
	_check(is_equal_approx(online.gain_factor("blood", 4, online.soul_bonuses(), online.resonance_bonuses(), TalentSystem.Effects.new()), 4.4), "Gain x4 x1.1 once")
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
		and after.economy.soul_shards == BigNumber.parse("67").serialize(), "Exactly one rank and payout across reload")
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
