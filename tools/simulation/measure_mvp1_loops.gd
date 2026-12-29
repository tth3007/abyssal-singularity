extends SceneTree

const HORIZON := 28_800
const RESET_LIMIT := 5
const SHOP_ORDER: Array[String] = ["multiplier", "speed", "ascension_gain", "exponent"]
const EARLY_LINKS: Array[String] = ["blood_flame", "light_nature"]

var _catalog: ConfigCatalog


func _initialize() -> void:
	_catalog = ConfigService.new().load_catalog()
	if _catalog == null:
		quit(1)
		return
	for scenario: Array in [
		["active_plain", 2, false, false, RESET_LIMIT],
		["active_shop", 2, true, false, RESET_LIMIT],
		["active_shop_links", 2, true, true, RESET_LIMIT],
		["check_in_shop_links", 30, true, true, RESET_LIMIT],
		["idle_5m_shop_links", 300, true, true, RESET_LIMIT],
		["push_active", 2, false, false, 0],
		["push_check_in", 30, false, false, 0],
		["push_idle_5m", 300, false, false, 0],
		["idle_no_actions", HORIZON + 1, false, false, 0],
	]:
		var result := _measure(scenario)
		if result.is_empty():
			push_error("Measurement failed for " + scenario[0])
			quit(1)
			return
		print(JSON.stringify(result))
	quit()


func _measure(scenario: Array) -> Dictionary:
	var state := GameBootstrap.create_state(_catalog)
	var game := GameManagerNode.new()
	GameBootstrap.start_with_catalog(game, _catalog, state)
	var result := _play(game, state, scenario)
	game.free()
	return result


func _play(game: GameManagerNode, state: GameState, scenario: Array) -> Dictionary:
	var interval: int = scenario[1]
	var resets: int = scenario[4]
	var unlocks := {"blood": 0}
	var loops: Array[Dictionary] = []
	var previous_reset := 0
	var elapsed := 0
	for second: int in range(interval, HORIZON + 1, interval):
		if not _advance(game, interval):
			return {}
		elapsed = second
		if resets > 0 and game.preview_rebirth().ok:
			var row := _reset(game, state, scenario[2])
			if row.is_empty():
				return {}
			row["at"] = second
			row["duration"] = second - previous_reset
			previous_reset = second
			loops.append(row)
			if loops.size() == resets:
				break
		else:
			_buy_and_ascend(game, state, unlocks, second, resets == 0)
			if scenario[3] and state.rebirth_count > 0 and not _link_open_pairs(game, state):
				return {}
			if resets == 0 and unlocks.size() == _catalog.rune_ids().size():
				break
	if loops.size() < resets or (resets == 0 and unlocks.size() < _catalog.rune_ids().size()):
		if not _advance(game, HORIZON - elapsed):
			return {}
		elapsed = HORIZON
	return {"scenario": scenario[0], "elapsed": elapsed, "loops": loops,
		"unlocks": unlocks, "essence": state.economy.essence.serialize()}


func _advance(game: GameManagerNode, seconds: int) -> bool:
	return seconds == 0 or game._runtime.advance(seconds) == roundi(seconds / _catalog.game.tick_seconds)


func _buy_and_ascend(
		game: GameManagerNode, state: GameState, unlocks: Dictionary, second: int, push: bool
) -> void:
	var ids := _catalog.rune_ids()
	for id: String in ids:
		if not state.runes[id].unlocked and game.buy_rune(id).ok and not unlocks.has(id):
			unlocks[id] = second
	for id: String in ids:
		if state.runes[id].unlocked:
			game.buy_levels(id, "max")
	if push:
		for id: String in ids:
			if state.runes[id].unlocked and game.preview_ascension(id).ok:
				game.ascend(id)
	elif state.runes.blood.ascension == 0 and game.preview_ascension("blood").ok:
		game.ascend("blood")


func _reset(game: GameManagerNode, state: GameState, shop: bool) -> Dictionary:
	var before := state.rebirth_count
	var essence := state.economy.essence.serialize()
	var reward := game.preview_rebirth().reward
	var wallet := state.economy.soul_shards.add(reward)
	if not game.rebirth().ok or state.rebirth_count != before + 1 \
			or state.economy.essence.compare(BigNumber.new()) != 0 \
			or state.economy.soul_shards.compare(wallet) != 0:
		return {}
	if shop:
		for id: String in SHOP_ORDER:
			if game.preview_soul_upgrade(id).ok and not game.buy_soul_upgrade(id).ok:
				return {}
	return {"reward": reward.serialize(), "essence": essence,
		"wallet": state.economy.soul_shards.serialize(), "shop": state.soul_upgrades.duplicate()}


func _link_open_pairs(game: GameManagerNode, state: GameState) -> bool:
	var ready := state.unlocked_rune_ids()
	var links := state.resonance_links.duplicate()
	for id: String in EARLY_LINKS:
		var pair := _catalog.resonance_pair(id)
		if not links.has(id) and ready.has(pair.rune_ids[0]) and ready.has(pair.rune_ids[1]):
			links.append(id)
	return links == state.resonance_links or game.set_resonance(links).ok
