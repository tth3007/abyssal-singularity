extends RefCounted

const FIXTURES := preload("res://scripts/core/qa/qa_fixtures.gd")
const CODE := ProgressionResult.Code
const NOW := 1_800_000_000
var _failures := PackedStringArray()
var _catalog: ConfigCatalog
var _codec: SaveCodec
var _directory: String


func run(directory: String) -> PackedStringArray:
	_directory = directory
	_catalog = ConfigService.new().load_catalog("res://data", true)
	if _catalog == null:
		return ["Dark Hall catalog invalid"]
	_codec = SaveCodec.new(_catalog, GameBootstrap.create_pricing(_catalog))
	_purchase_and_reset()
	_discount_and_production()
	_save_compatibility()
	_cleanup()
	return _failures


func _purchase_and_reset() -> void:
	var state := FIXTURES.scenario(_catalog, "dark-hall-ready")
	var game := GameManagerNode.new()
	GameBootstrap.start_with_catalog(game, _catalog, state)
	state.breakthroughs = 1
	_check(game.preview_dark_hall("matter_reward").error_code == CODE.LOCKED, "DP1 Dark Hall locked")
	state.breakthroughs = 2
	_check(game.preview_dark_hall("convergence_yield").error_code == CODE.LOCKED, "Convergence upgrade gated")
	_check(game.preview_dark_hall("unknown").error_code == CODE.INVALID_TARGET, "Unknown item rejected")
	state.dark_matter = 1
	_check(game.preview_dark_hall("matter_reward").error_code == CODE.INSUFFICIENT_MATTER, "Wallet insufficient")
	state.dark_matter = 100
	var original := game.preview_dark_hall("matter_reward")
	_check(original.cost == 2 and game.buy_matter_upgrade(original).ok and state.dark_matter == 98,
		"First reward upgrade purchased with exact debit")
	_check(game.buy_matter_upgrade(original).error_code == CODE.STALE_QUOTE, "Stale quote rejected")
	for price: int in [5, 12]:
		var quote := game.preview_dark_hall("matter_reward")
		_check(quote.cost == price and game.buy_matter_upgrade(quote).ok, "Next exact reward price")
	_check(state.dark_matter == 81 and state.dark_hall_levels.matter_reward == 3,
		"All ranks and precise wallet")
	_check(game.preview_dark_hall("matter_reward").error_code == CODE.LEVEL_CAP, "MAX")
	state.economy.essence = BigNumber.parse("1e42")
	var quote := game.preview_breakthrough()
	_check(quote.ok and quote.reward == 7 and game.breakthrough(quote).ok and state.dark_matter == 88
		and state.dark_hall_levels.matter_reward == 3, "Bonus and ranks preserved through lower reset")
	state.breakthroughs = 9
	state.awakening.ts = 10
	state.rebirth_count = 100
	state.economy.essence = BigNumber.parse("1e56")
	var final := game.preview_breakthrough()
	_check(final.ok and final.reward == 14 and game.breakthrough(final).ok and state.breakthroughs == 10
		and state.dark_matter == 102 and state.secret_seals == 10 and state.dark_hall_levels.matter_reward == 3,
		"Final reward bonus once and permanent levels survive Hợp Nhất")
	var view := game.ui_snapshot("x1", "singularity")
	view.dark_hall.rows[0].level = 99
	_check(state.dark_hall_levels.matter_reward == 3, "View detached")
	game.free()


func _discount_and_production() -> void:
	var state := FIXTURES.scenario(_catalog, "dark-hall-converged")
	state.purification.owned[3] = BigNumber.parse("10")
	state.purification.bought[3] = 10
	state.economy.essence = BigNumber.parse("1e38")
	var game := GameManagerNode.new()
	GameBootstrap.start_with_catalog(game, _catalog, state)
	var stale := game.preview_purification("star_realm")
	_check(game.buy_matter_upgrade(game.preview_dark_hall("purification_discount")).ok, "Buy price discount")
	_check(game.buy_purification(stale).error_code == CODE.STALE_QUOTE, "Old tier quote invalid after discount purchase")
	state.purification.bought[1] = 1
	state.purification.owned[1] = BigNumber.parse("1")
	_check(game.preview_purification("nebula").cost == 8, "ceil(5 * 1.6 * 0.9) exactly once")
	for index: int in 2:
		_check(game.buy_matter_upgrade(game.preview_dark_hall("purification_discount")).ok, "Discount cap ranks")
	_check(game.preview_purification("nebula").cost == 6, "ceil(8 * 0.7), not floor")
	# Exact boundary that distinguishes final rounding from discounting an already-rounded price.
	state.purification.bought[0] = 2
	state.purification.owned[0] = BigNumber.parse("2")
	_check(game.preview_purification("star_realm").cost == 18, "ceil(25.6 * 0.7) = 18")
	state.purification.owned[2] = BigNumber.parse("3")
	_check(game.buy_matter_upgrade(game.preview_dark_hall("energy_yield")).ok
		and game.buy_matter_upgrade(game.preview_dark_hall("convergence_yield")).ok, "Buy both yield upgrades")
	var ui := game.ui_snapshot("x1", "singularity")
	_check(BigNumber.deserialize(ui.purification.tiers.crystal.output_per_second).compare(BigNumber.parse("0.011")) == 0
		and is_equal_approx(ui.singularity.rate, 0.11), "UI rates use actual factors")
	var staged := state.simulation_copy()
	var fork := game._runtime.fork_for_elapsed(staged, 100)
	_check(not fork.has_failed() and staged.purification.energy.compare(BigNumber.parse("1.1")) == 0
		and staged.purification.owned[1].compare(BigNumber.parse("1.8")) == 0
		and staged.purification.owned[2].compare(BigNumber.parse("3.3")) == 0
		and staged.purification.owned[3].compare(BigNumber.parse("10.6")) == 0
		and staged.dark_matter == state.dark_matter + 11,
		"Offline uses one start snapshot; bonuses act once, not cascading")
	game._runtime.advance(0.25)
	_check(state.purification.energy.compare(BigNumber.parse("0.00275")) == 0
		and is_equal_approx(state.matter_remainder, 0.0275), "Online uses matching production modifier")
	game.free()


func _save_compatibility() -> void:
	var state := FIXTURES.scenario(_catalog, "dark-hall-ready")
	var v7: Dictionary = JSON.parse_string(_codec.encode(state, NOW, 0.0))
	v7.schema_version = 7
	v7.erase("dark_hall")
	v7.erase("phantoms")
	var original := JSON.stringify(v7)
	var decoded := _codec.decode(original)
	_check(decoded.state != null and decoded.state.dark_hall_levels.is_empty()
		and decoded.state.dark_matter == state.dark_matter, "Existing V2 schema 7 loads untouched with rank zero")
	var file := FileAccess.open(_directory.path_join(SaveService.MAIN), FileAccess.WRITE)
	file.store_string(original)
	file.close()
	var game := GameManagerNode.new()
	_check(GameBootstrap.start_from_storage(game, _catalog, _directory, func() -> int: return NOW)
		== SaveResult.Code.LOADED, "Boot previous V2 save")
	var quote := game.preview_dark_hall("energy_yield")
	var before := game.snapshot()
	file = FileAccess.open(_directory.path_join(SaveService.TEMP), FileAccess.WRITE)
	file.store_string("blocked")
	file.close()
	_check(game.buy_matter_upgrade(quote).error_code == CODE.SAVE_FAILED and game.snapshot() == before,
		"Failed persistence rolls back rank and debit")
	DirAccess.remove_absolute(_directory.path_join(SaveService.TEMP))
	_check(game.buy_matter_upgrade(quote).ok, "Successful purchase migrates V2 only")
	var saved := _codec.decode(FileAccess.get_file_as_string(_directory.path_join(SaveService.MAIN)))
	_check(saved.state != null and saved.state.dark_hall_levels.get("energy_yield") == 1
		and saved.state.dark_matter == 95, "Rank and debit roundtrip")
	_check(FileAccess.get_file_as_string(_directory.path_join(SaveService.BACKUP)) == original, "Original v7 backup retained")
	var raw: Dictionary = JSON.parse_string(_codec.encode(game._state, NOW, 0.0))
	for invalid: Dictionary in [{"energy_yield": 4}, {"unknown": 1}, {"convergence_yield": 1}, {"energy_yield": 0.5}]:
		raw.dark_hall = invalid
		_check(_codec.decode(JSON.stringify(raw)).code == SaveResult.Code.CORRUPT, "Reject invalid rank: " + str(invalid))
	game.free()


func _cleanup() -> void:
	for name: String in [SaveService.MAIN, SaveService.BACKUP, SaveService.TEMP]:
		var path := _directory.path_join(name)
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)


func _check(ok: bool, detail: String) -> void:
	if not ok:
		_failures.append(detail)
