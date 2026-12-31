extends SceneTree

const LOG_TOLERANCE := 1e-7
const PHASE_TOLERANCE := 1e-11
var _max_log_delta := 0.0
var _compared := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1:
		push_error("Pass the Python baseline trace JSON path after --.")
		quit(1)
		return
	var traces: Variant = JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	var catalog := ConfigService.new().load_catalog("res://data", true)
	if not traces is Array or traces.size() != 3 or catalog == null:
		push_error("Expected the three baseline policy traces and a validated catalog.")
		quit(1)
		return
	for trace: Dictionary in traces:
		if trace.candidate != "baseline" or not _replay(catalog, trace):
			push_error("Simulation parity failed for %s." % trace.policy)
			quit(1)
			return
	print("Python/Godot parity: %d checkpoints; max abs log10 delta %s." % [_compared, _max_log_delta])
	quit()


func _replay(catalog: ConfigCatalog, trace: Dictionary) -> bool:
	var state := GameBootstrap.create_state(catalog)
	var game := GameManagerNode.new()
	GameBootstrap.start_with_catalog(game, catalog, state)
	var tick := 0
	var rebirth_tick := -1
	for checkpoint: Dictionary in trace.checkpoints:
		var target := int(checkpoint.tick)
		while rebirth_tick < 0 and tick < target:
			if game._runtime.advance(catalog.game.tick_seconds) != 1:
				return _done(game, false, "Unexpected tick count")
			tick += 1
			if game.preview_rebirth().ok:
				rebirth_tick = tick
				if not _verify_rebirth(catalog, state):
					return _done(game, false, "Rebirth failed at the measured gate")
		if game._runtime.advance((target - tick) * catalog.game.tick_seconds) != target - tick:
			return _done(game, false, "Unexpected batch tick count")
		tick = target
		for action: Array in checkpoint.actions:
			if not _apply(game, action):
				return _done(game, false, "Tick %d: action %s rejected or bought a different quantity" % [tick, action])
		if not _compare_state(game.snapshot(), checkpoint):
			return _done(game, false, "Tick %d: checkpoint differs" % tick)
		_compared += 1
	print("%s: %d checkpoints, first Rebirth confirmed at tick %d." % [
		trace.policy, trace.checkpoints.size(), rebirth_tick
	])
	return _done(game, rebirth_tick == int(trace.milestones.get("first_rebirth", -1)), "First Rebirth tick differs")


func _verify_rebirth(catalog: ConfigCatalog, state: GameState) -> bool:
	var probe := GameManagerNode.new()
	GameBootstrap.start_with_catalog(probe, catalog, state.simulation_copy())
	var preview := probe.preview_rebirth()
	var result := probe.rebirth(preview)
	var snapshot := probe.snapshot()
	probe.free()
	return result.ok and snapshot.rebirth_count == 1 and snapshot.economy.soul_shards == preview.reward.serialize()


func _apply(game: GameManagerNode, action: Array) -> bool:
	var id: String = action[1]
	match action[0]:
		"unlock":
			return game.buy_rune(id).ok
		"buy":
			var result := game.buy_levels(id, action[2])
			return result.ok and result.levels_bought == int(action[3])
		"ascend":
			return game.ascend(id).ok
	return false


func _compare_state(actual: Dictionary, checkpoint: Dictionary) -> bool:
	if not _same_number(actual.economy.essence, checkpoint.balance):
		return false
	for id: String in checkpoint.runes:
		var match_rune: Array = checkpoint.runes[id]
		var rune: Dictionary = actual.runes[id]
		if rune.unlocked != match_rune[0] or rune.level != int(match_rune[1]) or rune.ascension != int(match_rune[2]):
			return false
		if absf(rune.phase - match_rune[5]) > PHASE_TOLERANCE:
			return false
		if not _same_number(rune.power, match_rune[4]):
			return false
		if BigNumber.deserialize(rune.mastery).compare(BigNumber.parse(str(int(match_rune[3])))) != 0:
			return false
	return true


func _same_number(serialized: Dictionary, expected_text: String) -> bool:
	var actual := BigNumber.deserialize(serialized)
	var expected := BigNumber.parse(expected_text)
	if expected == null or actual == null:
		return false
	if actual.compare(BigNumber.new()) == 0 or expected.compare(BigNumber.new()) == 0:
		return actual.compare(expected) == 0
	var delta := absf(actual.log10() - expected.log10())
	_max_log_delta = maxf(_max_log_delta, delta)
	return delta <= LOG_TOLERANCE


func _done(game: GameManagerNode, success: bool, detail: String) -> bool:
	game.free()
	if not success:
		push_error(detail)
	return success
