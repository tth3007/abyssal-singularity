extends RefCounted

const FIXTURES := preload("res://scripts/core/qa/qa_fixtures.gd")
const CODE := ProgressionResult.Code
const NOW := 1_800_000_000
var _failures := PackedStringArray()
var _catalog: ConfigCatalog
var _codec: SaveCodec
var _pricing: RuneUpgradePricing


func run(directory: String) -> PackedStringArray:
	_catalog = ConfigService.new().load_catalog("res://data", true)
	if _catalog == null:
		return ["Phantom catalog unavailable"]
	_pricing = GameBootstrap.create_pricing(_catalog)
	_codec = SaveCodec.new(_catalog, _pricing)
	_purchases_and_cooldown()
	_reset_priority()
	_shop_and_talent()
	_persistence(directory)
	return _failures


func _purchases_and_cooldown() -> void:
	var state := FIXTURES.scenario(_catalog, "phantom-ready")
	var game := GameManagerNode.new()
	GameBootstrap.start_with_catalog(game, _catalog, state)
	var phantom := game.phantoms
	state.breakthroughs = 2
	_check(phantom.preview_purchase("rune").error_code == CODE.LOCKED, "DP2 locked")
	state.breakthroughs = 3
	_check(phantom.preview_purchase("soul_shop").error_code == CODE.LOCKED, "DP5 gate")
	_check(phantom.preview_purchase("talent").error_code == CODE.LOCKED, "DP7 gate")
	state.purification.energy = BigNumber.parse("29")
	_check(phantom.preview_purchase("rune").error_code == CODE.INSUFFICIENT_ENERGY, "Energy affordability")
	state.purification.energy = BigNumber.parse("20000")
	var quote := phantom.preview_purchase("rune")
	_check(quote.ok and quote.cost.compare(BigNumber.parse("30")) == 0
		and state.phantoms.owned.is_empty() and state.phantoms.warning, "Preview is read-only")
	_check(phantom.purchase(quote).ok and state.purification.energy.compare(BigNumber.parse("19970")) == 0
		and "rune" in state.phantoms.enabled and phantom.purchase(quote).error_code == CODE.STALE_QUOTE, "Atomic single purchase")
	_check(phantom.purchase(phantom.preview_purchase("ascension")).ok and "ascension" not in state.phantoms.enabled,
		"Ascension default off")
	_check(phantom.purchase(phantom.preview_purchase("rebirth"), true).ok and "rebirth" not in state.phantoms.enabled
		and not state.phantoms.warning, "Rebirth default off; warning only saved on purchase")
	_check(phantom.set_enabled("rebirth", true).error_code == CODE.INVALID_TARGET
		and not phantom.set_minimum("0").ok and not phantom.set_minimum("1.5").ok, "Positive whole Rebirth threshold required")
	_check(phantom.set_minimum("2").ok and phantom.set_enabled("rebirth", true).ok
		and phantom.set_enabled("rebirth", false).ok, "Threshold and explicit opt-in")
	phantom.choose_mode("x10")
	state.economy.essence = BigNumber.parse("1e30")
	var before := state.runes.blood.level
	game._process(0.25)
	_check(state.runes.blood.level == before + 10 and state.phantoms.cooldowns.rune == 4, "Auto Rune mode and commit")
	game._process(0.75)
	_check(state.runes.blood.level == before + 10, "No action during cooldown")
	game._process(0.25)
	_check(state.runes.blood.level == before + 20, "At most one action per skill per second")
	var staged := state.simulation_copy()
	var saved := staged.phantoms.snapshot()
	var level := staged.runes.blood.level
	var fork := game._runtime.fork_for_elapsed(staged, 28800)
	_check(not fork.has_failed() and staged.runes.blood.level == level and staged.phantoms.snapshot() == saved,
		"Offline never runs automation or advances cooldown")
	game.free()


func _reset_priority() -> void:
	var state := FIXTURES.scenario(_catalog, "phantom-ready")
	for rune: RuneState in state.runes.values():
		rune.ascension = 4
		rune.level = _pricing.level_cap(4)
	state.economy.essence = BigNumber.parse("1e40")
	var game := GameManagerNode.new()
	GameBootstrap.start_with_catalog(game, _catalog, state)
	var phantom := game.phantoms
	phantom.purchase(phantom.preview_purchase("ascension"))
	phantom.purchase(phantom.preview_purchase("rebirth"))
	phantom.set_minimum("1")
	phantom.set_enabled("ascension", true)
	phantom.set_enabled("rebirth", true)
	_check(game.preview_rebirth().ok, "Fixture ready for both reset types")
	var cycle := state.awakening.ts
	game._process(0.25)
	_check(state.runes.blood.ascension == 5 and state.awakening.ts == cycle
		and state.phantoms.pending_rebirth, "One reset per tick; preserve Rebirth priority")
	game._process(0.25)
	_check(state.awakening.ts == cycle + 1 and not state.phantoms.pending_rebirth
		and state.phantoms.owned.size() == 2, "Next tick Rebirth wins, ranks and settings retained")
	game.free()


func _shop_and_talent() -> void:
	var state := FIXTURES.scenario(_catalog, "phantom-all")
	var game := GameManagerNode.new()
	GameBootstrap.start_with_catalog(game, _catalog, state)
	var phantom := game.phantoms
	phantom.purchase(phantom.preview_purchase("soul_shop"))
	phantom.purchase(phantom.preview_purchase("talent"))
	phantom.set_priority("soul_shop", "exponent")
	phantom.set_priority("talent", "architect")
	state.awakening.ts = 0
	game._process(0.25)
	_check(state.soul_upgrades.is_empty() and state.talents.size() == 1,
		"Soul Hall waits for the cycle gate; Talents stay open after a Breakthrough")
	state.talents.clear()
	state.phantoms.cooldowns.clear()
	state.awakening.ts = 10
	game._process(0.25)
	_check(state.soul_upgrades.get("exponent", 0) == 1 and state.talents.size() == 1
		and _catalog.talents.catalog().nodes[state.talents[0]].branch == "architect",
		"Use saved priority and first legal talent")
	_check(state.phantoms.cooldowns.soul_shop == 4 and state.phantoms.cooldowns.talent == 4,
		"Two skills can commit in same tick with independent cooldown")
	state.economy.essence = BigNumber.parse("1e55")
	var quote := game.preview_breakthrough()
	_check(quote.ok and game.breakthrough(quote).ok and state.phantoms.owned.size() == 2
		and state.phantoms.shop_priority == "exponent" and state.phantoms.talent_priority == "architect",
		"Lower breakthrough retains skills and preferences")
	game.free()


func _persistence(directory: String) -> void:
	var state := FIXTURES.scenario(_catalog, "phantom-ready")
	var old: Dictionary = JSON.parse_string(_codec.encode(state, NOW, 0.0))
	old.dark_hall = {"matter_reward": 1}
	old.schema_version = 8
	old.erase("phantoms")
	var original := JSON.stringify(old)
	var decoded := _codec.decode(original)
	_check(decoded.state != null and decoded.state.phantoms.owned.is_empty()
		and decoded.state.purification.energy.compare(state.purification.energy) == 0
		and decoded.state.dark_hall_levels.matter_reward == 1, "Schema 8 Core V2 defaults safely")
	var file := FileAccess.open(directory.path_join(SaveService.MAIN), FileAccess.WRITE)
	file.store_string(original)
	file.close()
	var game := GameManagerNode.new()
	_check(GameBootstrap.start_from_storage(game, _catalog, directory, func() -> int: return NOW)
		== SaveResult.Code.LOADED, "Load old V2 save")
	var quote := game.phantoms.preview_purchase("rune")
	var before := game.snapshot()
	file = FileAccess.open(directory.path_join(SaveService.TEMP), FileAccess.WRITE)
	file.store_string("blocked")
	file.close()
	_check(game.phantoms.purchase(quote, true).error_code == CODE.SAVE_FAILED and game.snapshot() == before
		and game.phantoms.warning_enabled(), "Failed save rolls back Energy, skill and warning preference")
	DirAccess.remove_absolute(directory.path_join(SaveService.TEMP))
	_check(game.phantoms.purchase(quote, true).ok and not game.phantoms.warning_enabled(), "Commit one skill with warning preference")
	var stored := _codec.decode(FileAccess.get_file_as_string(directory.path_join(SaveService.MAIN)))
	_check(stored.state != null and stored.state.phantoms.owned == ["rune"] and not stored.state.phantoms.warning
		and stored.state.purification.energy.compare(BigNumber.parse("19970")) == 0, "New schema loads rank, wallet, warning")
	_check(FileAccess.get_file_as_string(directory.path_join(SaveService.BACKUP)) == original, "Keep old V2 backup")
	# A failed staged automatic action must not publish a changed level or consume its cooldown.
	game._state.economy.essence = BigNumber.parse("1e40")
	game.phantoms.choose_mode("x10")
	var level := game._state.runes.blood.level
	file = FileAccess.open(directory.path_join(SaveService.TEMP), FileAccess.WRITE)
	file.store_string("blocked")
	file.close()
	game._process(0.25)
	_check(game._state.runes.blood.level == level and not game._state.phantoms.cooldowns.has("rune"),
		"Failed automatic save does not consume cooldown or publish level")
	DirAccess.remove_absolute(directory.path_join(SaveService.TEMP))
	game._process(0.25)
	var after := _codec.decode(FileAccess.get_file_as_string(directory.path_join(SaveService.MAIN)))
	_check(after.state != null and after.state.runes.blood.level == level + 10
		and after.state.phantoms.cooldowns.rune == 4, "Automatic level/debit/cooldown saved together")
	var raw: Dictionary = JSON.parse_string(_codec.encode(game._state, NOW, 0.0))
	raw.phantoms.enabled.append("rebirth")
	_check(_codec.decode(JSON.stringify(raw)).code == SaveResult.Code.CORRUPT, "Reject enabled without ownership")
	game.free()
	for name: String in [SaveService.MAIN, SaveService.BACKUP, SaveService.TEMP]:
		var path := directory.path_join(name)
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)


func _check(ok: bool, detail: String) -> void:
	if not ok:
		_failures.append(detail)
