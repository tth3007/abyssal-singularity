extends RefCounted

const OFFLINE := preload("res://tests/integration/offline_comparison.gd")

var _failures := PackedStringArray()
var _game: GameManagerNode
var _state: GameState
var _catalog: ConfigCatalog


func run(directory: String) -> PackedStringArray:
	_catalog = ConfigService.new().load_catalog()
	_game = GameManagerNode.new()
	_state = GameBootstrap.create_state(_catalog)
	GameBootstrap.start_with_catalog(_game, _catalog, _state)
	_check(_game.set_resonance(["blood_flame"]).error_code == ProgressionResult.Code.LOCKED,
		"Resonance must be gated by first Rebirth.")
	_state.economy.essence = BigNumber.parse("1e12")
	_check(_game.rebirth().ok, "Complete first Rebirth to open Resonance.")
	_validate_links()
	_production()
	_economy()
	_persistence(directory.path_join("resonance"))
	_game.free()
	print("Checked Resonance commands, effects, countdown, reset, saves and offline parity.")
	return _failures


func _validate_links() -> void:
	var before := _game.snapshot()
	var rejected := [
		[["blood_light"], ProgressionResult.Code.UNKNOWN_PAIR],
		[["flame_blood"], ProgressionResult.Code.UNKNOWN_PAIR],
		[["blood_flame", "blood_flame"], ProgressionResult.Code.RESONANCE_OVERLAP],
		[["blood_flame", "frost_storm", "time_void"], ProgressionResult.Code.RESONANCE_CAPACITY],
	]
	for test: Array in rejected:
		var links: Array[String] = []
		links.assign(test[0])
		_check(_game.set_resonance(links).error_code == test[1] and _game.snapshot() == before,
			"Invalid link set must be rejected atomically: %s." % [links])
	var pairs := _catalog.resonance_pairs()
	pairs.append(ResonancePairConfig.new({"id": "blood_frost", "rune_ids": ["blood", "frost"],
		"effect_type": "speed_multiplier", "value": 2.0}))
	_check(ResonanceHandler.new(pairs, 2).validate(["blood_flame", "blood_frost"], 1)
		== ProgressionResult.Code.RESONANCE_OVERLAP, "Different links cannot share an endpoint.")
	var links: Array[String] = ["blood_flame", "frost_storm"]
	_check(_game.set_resonance(["frost_storm"]).error_code == ProgressionResult.Code.LOCKED,
		"Two sealed endpoints prevent a new link.")
	_check(_game.set_resonance(["blood_flame"]).error_code == ProgressionResult.Code.LOCKED
		and _game.snapshot() == before, "One sealed endpoint prevents a new link without mutating state.")
	_state.economy.essence = BigNumber.parse("1e100")
	for id: String in _catalog.rune_ids():
		if not _state.runes[id].unlocked:
			_check(_game.buy_rune(id).ok, "Unlock %s through GameManager." % id)
	_check(_game.set_resonance(links).ok, "Two disjoint open pairs may be connected.")
	links.clear()
	_check(_game.snapshot().resonance_links.size() == 2, "The input and snapshot cannot mutate saved links.")


func _production() -> void:
	var runtime := _game._runtime
	var unlinked := _state.simulation_copy()
	unlinked.resonance_links.clear()
	var plain := GameBootstrap.create_runtime(_catalog, unlinked)
	var before := plain.cycle_timing()
	var after := runtime.cycle_timing()
	_check_countdown(after)
	for id: String in ["frost", "storm"]:
		_check(after[id].remaining < before[id].remaining and after[id].period < before[id].period, "Linked %s countdown must use linked speed." % id)
	for id: String in ["blood", "flame"]:
		_check(after[id] == before[id], "Gain links must leave %s countdown alone." % id)
	runtime.advance(52.0)
	plain.advance(52.0)
	for id: String in ["blood", "flame"]:
		var gain := BigNumber.deserialize(runtime.snapshot().runes[id].power)
		var normal := BigNumber.deserialize(plain.snapshot().runes[id].power)
		_check(gain.compare(normal.mul(BigNumber.parse("4"))) == 0 and
			_state.runes[id].mastery.compare(unlinked.runes[id].mastery) == 0,
			"Linked %s gains ×4 Power with normal Mastery." % id)
	for id: String in ["frost", "storm"]:
		_check(_state.runes[id].mastery.compare(unlinked.runes[id].mastery) > 0,
			"Linked %s must complete more actual cycles." % id)


func _check_countdown(timing: Dictionary[String, Dictionary]) -> void:
	var step := _catalog.game.tick_seconds
	for id: String in ["frost", "storm"]:
		var staged := _state.simulation_copy()
		var runtime := GameBootstrap.create_runtime(_catalog, staged)
		var starting := staged.runes[id].mastery
		runtime.advance(timing[id].remaining - step)
		_check(staged.runes[id].mastery.compare(starting) == 0, "Linked countdown must not skip a cycle.")
		runtime.advance(step)
		_check(staged.runes[id].mastery.compare(starting) > 0, "Linked countdown must end on the cycle tick.")


func _economy() -> void:
	_check(_game.set_resonance(["shadow_soul", "time_void"]).ok, "Change links without a charge.")
	_state.economy.essence = BigNumber.parse("1e13")
	_check(_game.preview_rebirth().reward.compare(BigNumber.parse("1")) == 0,
		"Moon–Sun no longer multiplies the Rebirth reward.")
	_state.economy.essence = BigNumber.parse("1e12")
	_check(_game.preview_rebirth().reward.compare(BigNumber.parse("1")) == 0,
		"The reward must retain the exact threshold result.")
	_check(is_equal_approx(_game._runtime.display_stats().exponent, 1.01),
		"Time–Void adds +0.01 Exponent.")
	# Isolate new income from the large Rebirth eligibility balance.
	_state.economy.essence = BigNumber.new()
	var plain := _state.simulation_copy()
	plain.resonance_links.clear()
	GameBootstrap.create_runtime(_catalog, plain).advance(0.25)
	_game._runtime.advance(0.25)
	_check(_state.economy.essence.compare(plain.economy.essence) > 0, "Income must use the linked Exponent.")
	_check(_game.set_resonance(["light_nature"]).ok, "Connect the global upgrade discount.")
	_state.economy.essence = BigNumber.parse("4")
	_check(not _game.buy_levels("blood", "x1").ok, "Boosted cost remains above 4 before any purchase.")
	_state.economy.essence = BigNumber.parse("1e100")
	var discounted := _game.ui_snapshot("x10", "runes").rune_actions.blood as Dictionary
	var available := _state.economy.essence
	_check(_game.set_resonance([]).ok and _state.economy.essence.compare(available) == 0,
		"Disconnect is free and removes bonuses.")
	var standard := _game.ui_snapshot("x10", "runes").rune_actions.blood as Dictionary
	# Independent decimal sums of the ten prices, with and without the 0.7 factor.
	var full := BigNumber.deserialize(standard.cost)
	var reduced := BigNumber.deserialize(discounted.cost)
	_check(absf(full.log10() - BigNumber.parse("97.9474769490413972880585937495").log10()) < 1e-13
		and absf(reduced.log10() - BigNumber.parse("68.5632338643289781016410156246").log10()) < 1e-13,
		"Discount must apply to the entire bulk quote.")
	_game.set_resonance(["light_nature"])
	_state.economy.essence = BigNumber.deserialize(discounted.cost)
	_check(_game.buy_levels("blood", "max").levels_bought == 10 and _state.economy.essence.compare(BigNumber.new()) == 0,
		"MAX, quote and debit must agree at the discounted bulk boundary.")


func _persistence(directory: String) -> void:
	var codec := SaveCodec.new(_catalog, GameBootstrap.create_pricing(_catalog))
	_game.set_resonance(["blood_flame", "frost_storm"])
	_game.set_reduced_motion(true)
	_game._runtime.advance(0.125)
	var remainder := _game._runtime.simulation_remainder()
	var saves := SaveService.new(codec, directory)
	_check(DirAccess.make_dir_absolute(directory) == OK and saves.load_game().code == SaveResult.Code.EMPTY,
		"Set up isolated Resonance storage.")
	_check(saves.save_game(_state, 1000, remainder) == SaveResult.Code.SAVED, "Save active links and Mastery.")
	# Compare both clocks from the identical serialized boundary. The live state
	# still carries guard digits beyond the persisted BigNumber precision.
	var saved := saves.load_game()
	_check(saved.state.snapshot() == _game._state.snapshot(), "Storage must preserve the visible progression.")
	var online := GameBootstrap.create_runtime(_catalog, saved.state, saved.remainder)
	var offline := GameManagerNode.new()
	GameBootstrap.start_from_storage(offline, _catalog, directory, func() -> int: return 1017)
	_check(offline.is_catching_up(), "Loaded active links must run through offline catch-up.")
	while offline.is_catching_up():
		offline._process(0.0)
	online.advance(17.0)
	_check(OFFLINE.same_progress(offline.snapshot(), online.snapshot()) and offline._runtime.simulation_remainder() == remainder,
		"Active effects, fractional remainder, currencies, cycles and Mastery match online/offline.")
	offline.free()
	saves.load_game()
	var old_mastery := _state.runes.blood.mastery
	_game.set_resonance(["shadow_soul", "frost_storm"])
	_state.economy.essence = BigNumber.parse("1e12")
	var expected_shards := _state.economy.soul_shards.add(BigNumber.parse("1"))
	_check(_game.rebirth().ok and _state.resonance_links == ["shadow_soul", "frost_storm"] and
		_state.economy.soul_shards.compare(expected_shards) == 0 and
		_state.runes.blood.mastery.compare(old_mastery) == 0 and
		_game._runtime.resonance_bonuses().speed_by_rune.is_empty() and
		_game._runtime.resonance_bonuses().soul_reward == 1.0,
		"Rebirth retains links and Mastery while links become dormant.")
	_check(saves.save_game(_state, 1017, remainder) == SaveResult.Code.SAVED and
		saves.load_game().state.snapshot() == _game._state.snapshot(), "Dormant links survive a V2 round trip.")
	_check(_game.set_resonance(["shadow_soul"]).ok and _state.resonance_links == ["shadow_soul"],
		"A dormant pair may be retained while another dormant pair is removed.")
	_check(_game.set_resonance(["shadow_soul", "frost_storm"]).error_code == ProgressionResult.Code.LOCKED,
		"A removed pair cannot be rebooked while sealed.")
	_state.economy.essence = BigNumber.parse("1e100")
	for id: String in ["flame", "light", "nature", "frost", "storm", "shadow", "soul"]:
		_check(_game.buy_rune(id).ok, "Reopen %s after Rebirth." % id)
	_check(_game._runtime.resonance_bonuses().gain_by_rune.get("shadow") == 6.0
		and _game.set_resonance(["shadow_soul", "frost_storm"]).ok,
		"A dormant link reactivates automatically and the removed pair can be linked after reopening.")
	for name: String in [SaveService.MAIN, SaveService.BACKUP, SaveService.TEMP]:
		var path := directory.path_join(name)
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(directory)


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)
