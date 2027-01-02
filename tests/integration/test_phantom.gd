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
	_balanced_upgrades()
	_rank_before_level()
	_skip_unaffordable()
	_unlock_first()
	_skip_capped()
	_max_then_ascend()
	_balanced_ascension()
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
	var flame_before := state.runes.flame.level
	game._process(0.25)
	_check(state.runes.blood.level == before + 10 and state.phantoms.cooldowns.rune == 4, "Auto Rune mode and commit")
	game._process(0.75)
	_check(state.runes.blood.level == before + 10, "No action during cooldown")
	game._process(0.25)
	_check(state.runes.blood.level == before + 10 and state.runes.flame.level == flame_before + 10,
		"At most one action per skill per second; next upgrade goes to Flame")
	var staged := state.simulation_copy()
	staged.phantoms.enabled.append("ascension")
	staged.runes.light.level = _pricing.level_cap(staged.runes.light.ascension)
	var saved := staged.phantoms.snapshot()
	var progress := _rune_progress(staged)
	var fork := game._runtime.fork_for_elapsed(staged, 28800)
	_check(not fork.has_failed() and _rune_progress(staged) == progress and staged.phantoms.snapshot() == saved,
		"T9: Offline never runs automation or advances cooldown")
	game.free()


func _training_state() -> GameState:
	var state := FIXTURES.scenario(_catalog, "phantom-ready")
	state.economy.essence = BigNumber.parse("1e40")
	return state


func _start_training(state: GameState, mode: String, ascend := false) -> GameManagerNode:
	var game := GameManagerNode.new()
	GameBootstrap.start_with_catalog(game, _catalog, state)
	var phantom := game.phantoms
	_check(phantom.purchase(phantom.preview_purchase("rune")).ok, "Training fixture owns Auto Rune")
	phantom.choose_mode(mode)
	if ascend:
		_check(phantom.purchase(phantom.preview_purchase("ascension")).ok
			and phantom.set_enabled("ascension", true).ok, "Training fixture enables Auto Ascension")
	return game


func _rune_progress(state: GameState) -> Array[Vector2i]:
	var progress: Array[Vector2i] = []
	for id: String in _catalog.rune_ids():
		var rune := state.runes[id]
		progress.append(Vector2i(rune.ascension, rune.level))
	return progress


func _balanced_upgrades() -> void:
	var state := _training_state()
	var ids := _catalog.rune_ids()
	var game := _start_training(state, "x10")
	_check(ids.size() == 10, "T1: Fixture contains ten Runes")
	for step: int in ids.size():
		game._process(0.25 if step == 0 else 1.0)
		for index: int in ids.size():
			var expected := 11 if index <= step else 1
			_check(state.runes[ids[index]].level == expected, "T1: Balanced x10 at step %d for %s" % [step + 1, ids[index]])
	game._process(1.0)
	_check(state.runes.blood.level == 21 and state.runes.flame.level == 11,
		"T1: Eleventh purchase returns to Blood")
	game.free()


func _rank_before_level() -> void:
	var state := _training_state()
	state.runes.blood.ascension = 1
	state.runes.flame.ascension = 0
	state.runes.flame.level = 50
	var game := _start_training(state, "x1")
	game._process(0.25)
	_check(state.runes.blood.level == 1 and state.runes.flame.level == 51,
		"T2: Lower rank wins even at a higher level")
	game.free()


func _skip_unaffordable() -> void:
	var state := _training_state()
	for id: String in _catalog.rune_ids():
		var rune := state.runes[id]
		rune.unlocked = id in ["blood", "flame", "light"]
		rune.ascension = 0
		rune.level = 3 if rune.unlocked else 1
	state.runes.blood.level = 2
	state.runes.light.level = 1
	state.economy.essence = BigNumber.parse("300")
	var game := _start_training(state, "x10")
	state.purification.energy = BigNumber.new()
	var balance := _essence_after_passive_tick(game)
	var handler := RunePurchaseHandler.new(_pricing)
	var factor := game._runtime.level_cost_factor()
	var skipped := handler.quote_levels("x10", 1, 0, _catalog.rune("light").base_upgrade_cost, balance, factor)
	var bought := handler.quote_levels("x10", 2, 0, _catalog.rune("blood").base_upgrade_cost, balance, factor)
	_check(skipped.result.error_code == PurchaseResult.Code.INSUFFICIENT_ESSENCE and bought.result.ok
		and balance.compare(_catalog.rune("nature").unlock_cost) < 0,
		"T3: First candidate is unaffordable and the second is affordable")
	if bought.result.ok:
		game._process(0.25)
		_check(state.runes.light.level == 1 and state.runes.blood.level == 12
			and state.economy.essence.compare(balance.sub(bought.cost)) == 0,
			"T3: Skip unaffordable target and debit the second purchase once")
	game.free()


func _essence_after_passive_tick(game: GameManagerNode) -> BigNumber:
	var passive := game._state.simulation_copy()
	var runtime := game._runtime.fork_for_elapsed(passive, 0)
	_check(runtime.advance(0.25) == 1 and not runtime.has_failed(), "Passive income reference tick")
	return passive.economy.essence


func _unlock_first() -> void:
	var state := _training_state()
	for id: String in _catalog.rune_ids():
		state.runes[id].unlocked = id == "blood"
	state.runes.blood.ascension = 0
	state.economy.essence = BigNumber.parse("1000")
	var game := _start_training(state, "x10")
	var balance := _essence_after_passive_tick(game)
	game._process(0.25)
	_check(state.runes.flame.unlocked and not state.runes.light.unlocked and state.runes.blood.level == 1
		and state.phantoms.cooldowns.rune == 4
		and state.economy.essence.compare(balance.sub(_catalog.rune("flame").unlock_cost)) == 0,
		"T4: Unlock the next Rune before buying levels")
	game.free()


func _skip_capped() -> void:
	for mode: String in ["x10", "x100"]:
		var state := _training_state()
		var rank_cap := _catalog.ascension.rank_cap(state.breakthroughs)
		var blood_cap := _pricing.level_cap(rank_cap)
		var flame_cap := _pricing.level_cap(1)
		state.runes.blood.ascension = rank_cap
		state.runes.blood.level = blood_cap
		state.runes.flame.ascension = 1
		state.runes.flame.level = flame_cap - 2
		state.runes.light.ascension = 0
		state.runes.light.level = _pricing.level_cap(0)
		var game := _start_training(state, mode)
		game._process(0.25)
		_check(state.runes.blood.level == blood_cap and state.runes.flame.level == flame_cap
			and state.runes.light.level == _pricing.level_cap(0)
			and state.phantoms.cooldowns.rune == 4, "T5: Skip capped Rune and buy remaining levels in " + mode)
		game.free()


func _max_then_ascend() -> void:
	var state := _training_state()
	for rune: RuneState in state.runes.values():
		rune.ascension = 0
		rune.level = 3
	state.runes.blood.level = 1
	state.runes.flame.level = 2
	var game := _start_training(state, "max", true)
	game._process(0.25)
	_check(state.runes.blood.ascension == 1 and state.runes.blood.level == 1
		and state.runes.flame.level == 2 and state.phantoms.cooldowns.rune == 4
		and state.phantoms.cooldowns.ascension == 4, "T6: MAX and Ascension commit together")
	game._process(1.0)
	_check(state.runes.blood.ascension == 1 and state.runes.blood.level == 1
		and state.runes.flame.ascension == 1 and state.runes.flame.level == 1,
		"T6: Next second targets the lowest remaining progress")
	game.free()


func _balanced_ascension() -> void:
	var state := _training_state()
	state.runes.blood.ascension = 2
	state.runes.blood.level = _pricing.level_cap(2)
	state.runes.flame.ascension = 1
	state.runes.flame.level = _pricing.level_cap(1)
	var game := GameManagerNode.new()
	GameBootstrap.start_with_catalog(game, _catalog, state)
	var phantom := game.phantoms
	_check(phantom.purchase(phantom.preview_purchase("ascension")).ok
		and phantom.set_enabled("ascension", true).ok, "T7: Ascension fixture")
	game._process(0.25)
	_check(state.runes.blood.level == _pricing.level_cap(2)
		and state.runes.flame.ascension == 2 and state.runes.flame.level == 1
		and state.phantoms.cooldowns.ascension == 4, "T7: Ascend the lower eligible rank first")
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
	_check_automatic_save(game, directory)
	var raw: Dictionary = JSON.parse_string(_codec.encode(game._state, NOW, 0.0))
	raw.phantoms.enabled.append("rebirth")
	_check(_codec.decode(JSON.stringify(raw)).code == SaveResult.Code.CORRUPT, "Reject enabled without ownership")
	game.free()
	for name: String in [SaveService.MAIN, SaveService.BACKUP, SaveService.TEMP]:
		var path := directory.path_join(name)
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)


func _check_automatic_save(game: GameManagerNode, directory: String) -> void:
	var temp_path := directory.path_join(SaveService.TEMP)
	var state := game._state
	state.economy.essence = BigNumber.parse("1e12")
	game.phantoms.choose_mode("x10")
	var progress := _rune_progress(state)
	var cooldowns := state.phantoms.cooldowns.duplicate()
	var balance := _essence_after_passive_tick(game)
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	file.store_string("blocked")
	file.close()
	game._process(0.25)
	_check(_rune_progress(state) == progress and state.phantoms.cooldowns == cooldowns
		and state.economy.essence.compare(balance) == 0,
		"T8: Failed automatic save leaves progress, net wallet and cooldown unchanged")
	DirAccess.remove_absolute(temp_path)
	balance = _essence_after_passive_tick(game)
	var blood := state.runes.blood
	var quote := RunePurchaseHandler.new(_pricing).quote_levels("x10", blood.level, blood.ascension,
		_catalog.rune("blood").base_upgrade_cost, balance, game._runtime.level_cost_factor())
	_check(quote.result.ok, "T8: The original target is still affordable")
	if not quote.result.ok:
		return
	game._process(0.25)
	var after := _codec.decode(FileAccess.get_file_as_string(directory.path_join(SaveService.MAIN)))
	progress[0].y += 10
	_check(after.state != null and _rune_progress(after.state) == progress
		and after.state.economy.essence.compare(balance.sub(quote.cost)) == 0
		and after.state.phantoms.cooldowns.rune == 4, "T8: Retry saves the same selection, debit and cooldown together")


func _check(ok: bool, detail: String) -> void:
	if not ok:
		_failures.append(detail)
