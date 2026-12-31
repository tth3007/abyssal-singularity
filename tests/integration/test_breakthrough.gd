extends RefCounted

const FIXTURES := preload("res://scripts/core/qa/qa_fixtures.gd")
const CODE := ProgressionResult.Code
const NOW := 5000

var _catalog := ConfigService.new().load_catalog("res://data", true)
var _codec := SaveCodec.new(_catalog, GameBootstrap.create_pricing(_catalog))
var _directory: String
var _failures := PackedStringArray()


func run(directory: String) -> PackedStringArray:
	_directory = directory
	_numeric()
	_transaction()
	_boundary()
	_offline()
	return _failures


func _numeric() -> void:
	var handler := _catalog.breakthrough
	for value: String in ["0", "1e299", "9.99999999999999e299"]:
		var quote := handler.preview(10, BigNumber.parse(value), 0, 0, 0)
		_check(quote.error_code == CODE.BELOW_THRESHOLD and quote.reward == 0, "Closed at " + value)
	var bands := {"1e300": 1, "9.99999999999999e302": 1, "1e303": 2, "1e308": 3, "1e324": 5,
		"1e10000000000000298": 99999999, "1e10000000000000299": 100000000, "1e9223372036854775807": 3037000499}
	for value: String in bands:
		var expected: int = bands[value]
		var quote := handler.preview(10, BigNumber.parse(value), 0, 0, 0)
		_check(quote.ok and quote.reward == expected, "Exact band " + value + " got " + str(quote.reward))
	var essence := BigNumber.parse("1e303")
	var limit := BreakthroughHandler.LIMIT
	_check(handler.preview(10, essence, 1, limit - 2, 0).ok
		and handler.preview(10, essence, 1, limit - 1, 0).error_code == CODE.NUMERIC_LIMIT
		and handler.preview(10, essence, 1, 0, limit).error_code == CODE.NUMERIC_LIMIT, "Exact wallet and revision limits")
	_check(not handler.preview(9, essence, 0, 0, 0).ok, "Current cycle required")


func _fixture() -> GameState:
	var state := FIXTURES.scenario(_catalog, "ts10-transcendence")
	state.economy.essence = BigNumber.parse("1e324")
	state.awakening.legacy_pairs = ["shadow_soul"]
	state.awakening.purchased_pairs = ["frost_storm"]
	state.resonance_links = ["shadow_soul", "frost_storm"]
	state.awakening.purchased_forms = ["luan_chuyen"]
	state.awakening.selected = "luan_chuyen"
	state.awakening.slots = _catalog.awakening.forms.luan_chuyen.slots.duplicate()
	state.awakening.ranks.blood = 1
	state.soul_upgrades.multiplier = 2
	state.talents = ["huyet_no"]
	state.buy_mode = "max"
	state.reduced_motion = true
	for rune: RuneState in state.runes.values():
		rune.ascension = 5
	state.runes.blood.phase = 0.75
	state.runes.blood.level = 50
	state.runes.blood.mastery_lifetime = BigNumber.parse("1e309")
	return state


func _transaction() -> void:
	var state := _fixture()
	var raw: Dictionary = JSON.parse_string(_codec.encode(state, NOW, 0.125))
	raw.erase("singularity")
	raw.schema_version = 3
	var original := JSON.stringify(raw)
	_write(SaveService.MAIN, original)
	var game := _boot()
	var quote := game.preview_breakthrough()
	var rank := game.preview_awakening(AwakeningQuote.Action.RANK, "blood")
	var talent := game.preview_talent(TalentSystem.RESPEC)
	var rebirth := game.preview_rebirth()
	_check(rank.ok and talent.ok and quote.ok and quote.reward == 5 and rebirth.ok, "Live v3 quotes")
	var events: Array[int] = []
	game.state_changed.connect(func() -> void: events.append(game.breakthrough(quote).error_code))
	_write(SaveService.TEMP, "external change")
	_check(game.breakthrough(quote).error_code == CODE.SAVE_FAILED and events.is_empty()
		and game.snapshot() == state.snapshot() and game._state.talents == state.talents
		and _read(SaveService.MAIN) == original, "Write failure leaves state, revision and main intact")
	DirAccess.remove_absolute(_directory.path_join(SaveService.TEMP))
	_check(game.breakthrough(quote).ok and events == [CODE.UNAVAILABLE], "Only one commit with reentrant listener")
	_check(game.confirm_awakening(rank).error_code == CODE.STALE_QUOTE and game.confirm_talent(talent).error_code == CODE.STALE_QUOTE
		and game.rebirth(rebirth).error_code == CODE.STALE_QUOTE and game.breakthrough(quote).error_code == CODE.STALE_QUOTE,
		"Every old quote invalidated")
	_check(_read(SaveService.BACKUP) == original, "Backup is byte-identical v3")
	var after := game.snapshot()
	game.free()
	game = _boot()
	_check(game.snapshot() == after and game.breakthrough(quote).error_code == CODE.STALE_QUOTE, "No replay on reload")
	_verify_reset(game, state)
	game.free()
	_write(SaveService.MAIN, "{")
	var recovery := SaveService.new(_codec, _directory).load_game()
	_check(recovery.code == SaveResult.Code.RECOVERED_BACKUP and recovery.state.snapshot() == state.snapshot(),
		"Recover complete original without mixing in a reward")
	_cleanup()


func _verify_reset(game: GameManagerNode, before: GameState) -> void:
	var state := game._state
	var build := state.awakening
	_check(state.breakthroughs == 1 and state.dark_matter == 5 and build.ts == 0 and build.revision == 1
		and state.rebirth_count == before.rebirth_count and state.reduced_motion and state.buy_mode == "max"
		and game._runtime.simulation_remainder() == 0.125, "Permanent access, wallet, history and settings")
	_check(state.talents.is_empty() and state.soul_upgrades.is_empty() and state.economy.snapshot() == EconomyState.new().snapshot()
		and build.purchased_pairs.is_empty() and build.purchased_forms.is_empty() and build.ranks.is_empty()
		and build.legacy_pairs == ["shadow_soul"] and state.resonance_links == ["shadow_soul"]
		and build.selected == "tu_linh" and build.slots == before.awakening.slots, "Lower build and safe preferences")
	for id: String in state.runes:
		var initial := RuneState.initial(_catalog.rune(id))
		initial.mastery_lifetime = before.runes[id].mastery_lifetime
		_check(initial.snapshot() == state.runes[id].snapshot(), "Rune and lifetime " + id)
	_check(game.ui_snapshot("x1", "singularity").access.singularity and not game._runtime.transcended()
		and game._runtime.resonance_bonuses().active.is_empty() and not game.preview_breakthrough().ok, "Relock effects")
	state.economy.essence = BigNumber.parse("1e325")
	_check(not game.preview_breakthrough().ok, "Lifetime never substitutes for current TS")
	var fresh := state.simulation_copy()
	fresh.rebirth_count = 10
	var next := FIXTURES.edit(_catalog, fresh, "cycle", "10")
	_check(next != null and next.rebirth_count == 20 and next.dark_matter == 5, "GM can stage the next cycle")


func _boundary() -> void:
	var state := _fixture()
	state.rebirth_count = 90
	state.breakthroughs = 8
	state.dark_matter = 32
	var game := GameManagerNode.new()
	GameBootstrap.start_with_catalog(game, _catalog, state)
	var before := game.preview_breakthrough()
	_check(game.set_reduced_motion(false).ok and game.breakthrough(before).error_code == CODE.STALE_QUOTE,
		"Revision invalidates an otherwise identical quote")
	var stale := game.preview_breakthrough()
	state.economy.essence = BigNumber.parse("1e303")
	_check(game.breakthrough(stale).error_code == CODE.STALE_QUOTE, "Reward band changed without a command")
	_check(game.breakthrough(game.preview_breakthrough()).ok and state.breakthroughs == 9 and state.dark_matter == 34,
		"Ninth lower reset credits existing wallet")
	game.free()
	state = _fixture()
	state.rebirth_count = 110
	for count: int in [9, 10]:
		state.breakthroughs = count
		game = GameManagerNode.new()
		GameBootstrap.start_with_catalog(game, _catalog, state)
		var original := game.snapshot()
		_check(game.preview_breakthrough().at_boundary and not game.breakthrough(stale).ok and original == game.snapshot(),
			"Final transaction and post-Convergence are guarded")
		game.free()
	state.breakthroughs = 1
	var raw: Dictionary = JSON.parse_string(_codec.encode(state, NOW, 0.0))
	for amount: Variant in ["-1", "00", "1.0", 1, "9007199254740992", "9223372036854775809"]:
		raw.singularity.dark_matter = amount
		_check(_codec.decode(JSON.stringify(raw)).state == null, "Reject noncanonical wallet " + str(amount))
	raw.singularity.dark_matter = "1"
	for count: Variant in [-1, 0, 0.5, 10, "1"]:
		raw.singularity.count = count
		_check(_codec.decode(JSON.stringify(raw)).state == null, "Reject invalid count " + str(count))


func _offline() -> void:
	var state := _fixture()
	state.breakthroughs = 1
	state.dark_matter = 50
	_write(SaveService.MAIN, _codec.encode(state, NOW, 0.125))
	var game := _boot(2)
	var online := GameBootstrap.create_runtime(_catalog, state, 0.125)
	_check(game.is_catching_up() and game.breakthrough(null).error_code == CODE.UNAVAILABLE, "No commands during catch-up")
	while game.is_catching_up():
		game._process(0.0)
	online.advance(2.0)
	_check(game.snapshot() == online.snapshot() and game.preview_breakthrough().ok
		and game.snapshot().singularity == {"count": 1, "dark_matter": "50"}, "No automatic reset or credit")
	game.free()
	_cleanup()


func _boot(elapsed := 0) -> GameManagerNode:
	var game := GameManagerNode.new()
	var status := GameBootstrap.start_from_storage(game, _catalog, _directory, func() -> int: return NOW + elapsed)
	_check(status == SaveResult.Code.LOADED, "Load through production bootstrap")
	return game


func _write(name: String, text: String) -> void:
	var file := FileAccess.open(_directory.path_join(name), FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _read(name: String) -> String:
	return FileAccess.get_file_as_string(_directory.path_join(name))


func _cleanup() -> void:
	for file: String in [SaveService.MAIN, SaveService.BACKUP]:
		DirAccess.remove_absolute(_directory.path_join(file))


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)
