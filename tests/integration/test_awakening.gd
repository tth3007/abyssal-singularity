extends RefCounted

const ACTION := AwakeningQuote.Action
const CODE := ProgressionResult.Code
const THRESHOLDS := [12, 20, 21, 23, 24, 25, 26, 27, 28, 29, 29]
const ALL := [0, 1, 0, 1, 1, 2, 2, 2, 3, 3, 3]
const SUBSET := [0, 0, 2, 2, 2, 0, 3, 3, 0, 4, 4]
const SUBSET_SIZE := [0, 0, 5, 5, 8, 0, 5, 8, 0, 5, 5]
const REWARDS := [[3, 4, 6], [3, 4, 6], [4, 6, 8], [5, 7, 10], [6, 9, 12], [8, 12, 16],
	[11, 16, 22], [14, 21, 28], [18, 27, 36], [22, 33, 44], [22, 33, 44]]

var _catalog: ConfigCatalog
var _failures := PackedStringArray()
var _game: GameManagerNode
var _state: GameState


func run() -> PackedStringArray:
	var service := ConfigService.new()
	_catalog = service.load_catalog("res://data", true)
	if _catalog == null:
		return service.errors()
	_gates()
	_permissions()
	_forms()
	_ranks()
	_numeric()
	return _failures


func _start(ts: int, count: int = 0) -> void:
	_state = GameBootstrap.create_state(_catalog)
	_state.rebirth_count = ts + 20
	_state.awakening.ts = ts
	_state.economy.soul_shards = BigNumber.parse("100")
	for rune: RuneState in _state.runes.values():
		rune.unlocked = true
		rune.ascension = count
	_game = GameManagerNode.new()
	GameBootstrap.start_with_catalog(_game, _catalog, _state)


func _gates() -> void:
	for ts: int in THRESHOLDS.size():
		_start(ts, ALL[ts])
		_state.economy.essence = BigNumber.parse("1e%d" % THRESHOLDS[ts])
		if ts == 0:
			_state.runes.flame.ascension = 1
			_check(not _game.preview_rebirth().ok, "TS1 specifically requires Blood Ascension")
			_state.runes.blood.ascension = 1
		if ts == 2:
			_set_ranks(2, 5)
			_check(not _game.preview_rebirth().ok, "TS3 needs both free pairs")
			_check(_game.set_resonance(["light_nature", "blood_flame"]).ok, "Free defaults")
			_set_ranks(0, 5)
		if ts == 3:
			_set_ranks(2, 5)
			_swap()
			_check(not _game.preview_rebirth().ok, "TS4 needs exact form")
			_swap()
		if SUBSET[ts] > 0:
			_set_ranks(ALL[ts], 5)
			_set_ranks(SUBSET[ts], SUBSET_SIZE[ts] - 1)
			_check(not _game.preview_rebirth().ok, "One Rune short of subset %d" % ts)
			_set_ranks(SUBSET[ts], SUBSET_SIZE[ts])
		if ALL[ts] > 0:
			_state.runes.void.ascension -= 1
			_check(not _game.preview_rebirth().ok, "All threshold %d" % ts)
			_state.runes.void.ascension += 1
		_state.runes.void.unlocked = false
		_check(not _game.preview_rebirth().ok, "All open %d" % ts)
		_state.runes.void.unlocked = true
		_bands(ts)
		var quote := _game.preview_rebirth()
		var after: Dictionary = _game.rebirth_comparison().after
		_check(_game.rebirth(quote).ok and _game.snapshot() == after and
			_state.awakening.ts == ts + 1 and _state.rebirth_count == ts + 21,
			"TS increment once %d" % ts)
		_check(not _game.rebirth(quote).ok and _catalog.cycle_gates.transcendence_open(_state.awakening.ts) == (ts >= 9),
			"TS10 boundary and no duplicate reset")
		_game.free()


func _set_ranks(level: int, count: int) -> void:
	for i: int in count:
		_state.runes[_state.ordered_rune_ids()[i]].ascension = level


func _bands(ts: int) -> void:
	var exponent: int = THRESHOLDS[ts]
	var rewards: Array = REWARDS[ts]
	_state.economy.essence = BigNumber.new()
	_check(not _game.preview_rebirth().ok, "Zero fails")
	for band: int in 3:
		var edge := exponent + band
		_state.economy.essence = BigNumber.parse("9.99999999999999e%d" % (edge - 1))
		var below := _game.preview_rebirth()
		_check((not below.ok if band == 0 else _reward(below, rewards[band - 1])), "Below %d" % edge)
		_state.economy.essence = BigNumber.parse("1e%d" % edge)
		_check(_reward(_game.preview_rebirth(), rewards[band]), "At %d" % edge)
	_state.economy.essence = BigNumber.parse("1e900")
	_check(_reward(_game.preview_rebirth(), rewards[2]), "Huge base cap")


func _permissions() -> void:
	_start(0)
	_check(not _game.set_resonance(["blood_flame"]).ok, "No lifetime bypass")
	for row: Array in [["frost_storm", 2, 2], ["shadow_soul", 4, 5], ["time_void", 7, 10]]:
		var id: String = row[0]
		_state.awakening.ts = row[1] - 1
		_check(not _game.preview_awakening(ACTION.PAIR, id).ok, "Early " + id)
		_state.awakening.ts += 1
		_check(not _game.set_resonance([id]).ok, "Not owned " + id)
		_buy(ACTION.PAIR, id, row[2])
		_check(_game._runtime.resonance_bonuses().active.is_empty(), "Purchase never activates")
		_check(not _game.preview_awakening(ACTION.PAIR, id).ok, "Owned " + id)
	_check(_game.set_resonance(["time_void", "light_nature"]).ok, "Two allowed")
	_check(not _game.set_resonance(["time_void", "time_void"]).ok and
		not _game.set_resonance(["time_void", "light_nature", "blood_flame"]).ok, "Unique and capacity")
	var effects := _game._runtime.resonance_bonuses()
	_check(effects.upgrade_cost == 0.7 and effects.exponent == 0.01, "Cost and exponent")
	_state.runes.void.unlocked = false
	_check(_game._runtime.resonance_bonuses().exponent == 0.0, "Both open required")
	_game.free()


func _forms() -> void:
	_start(2)
	_check(_game._runtime.resonance_bonuses().income == 1.0, "TS2 dormant")
	_state.awakening.ts = 3
	_check(_game._runtime.resonance_bonuses().income == 1.2, "Free Tụ Linh")
	var boosted := BigNumber.deserialize(_game._runtime.display_stats().income)
	_swap()
	var plain := BigNumber.deserialize(_game._runtime.display_stats().income)
	_check(plain.mul(BigNumber.parse("1.2")).compare(boosted) == 0, "Single final income factor")
	for row: Array in [["luan_chuyen", 5, 6], ["ngung_hon", 8, 14]]:
		var id: String = row[0]
		_state.awakening.ts = row[1] - 1
		_check(not _game.preview_awakening(ACTION.FORM, id).ok, "Early form")
		_state.awakening.ts += 1
		_check(not _game.preview_awakening(ACTION.SELECT, id).ok, "Unowned form")
		_buy(ACTION.FORM, id, row[2])
		_buy(ACTION.SELECT, id, 0)
		_check(not _game.preview_awakening(ACTION.FORM, id).ok and
			_game._runtime.resonance_bonuses().form.is_empty(), "Mismatch and no repurchase")
		_state.awakening.slots = _catalog.awakening.forms[id].slots.duplicate()
		var effects := _game._runtime.resonance_bonuses()
		_check(effects.form == id and effects.income == 1.0 and
			effects.form_speed == (1.35 if id == "luan_chuyen" else 1.0) and
			effects.exponent == (0.008 if id == "ngung_hon" else 0.0), "One exact form")
	_buy(ACTION.PAIR, "shadow_soul", 5)
	_game.set_resonance(["shadow_soul"])
	for rune: RuneState in _state.runes.values():
		rune.ascension = 4
	_state.economy.essence = BigNumber.parse("1e310")
	_check(_reward(_game.preview_rebirth(), 36), "Neither the pair nor the form changes 18 x 2")
	_check(_game.rebirth(_game.preview_rebirth()).ok and _state.awakening.selected == "ngung_hon" and
		_game._runtime.resonance_bonuses().form.is_empty(), "Dormant form after reset")
	_state.awakening.reset_lower_cycle(_state.resonance_links)
	_check(_state.awakening.purchased_forms.is_empty() and _state.awakening.purchased_pairs.is_empty()
		and _state.resonance_links.is_empty() and _state.awakening.selected == "tu_linh", "Revoke purchases")
	_game.free()


func _ranks() -> void:
	_start(5, 5)
	_check(not _game.preview_awakening(ACTION.RANK, "blood").ok, "Rank locked")
	_state.awakening.ts = 6
	for i: int in 5:
		_state.runes.blood.ascension = i
		_check(not _game.preview_awakening(ACTION.RANK, "blood").ok, "Must ascend first")
		_state.runes.blood.ascension += 1
		_buy(ACTION.RANK, "blood", 1 << i)
	_check(not _game.preview_awakening(ACTION.RANK, "blood").ok and
		_game._runtime.refinement("blood", 5) == 1.5 and _game._runtime.refinement("flame", 5) == 1.0, "Per-rune cap")
	_state.economy.essence = BigNumber.parse("1e200")
	_check(_game.rebirth(_game.preview_rebirth()).ok and _state.awakening.ranks.blood == 5
		and _game._runtime.refinement("blood", 0) == 1.0, "Rank dormant")
	_state.runes.blood.level = 100
	var preview := _game.preview_ascension("blood")
	_check(preview.ok and is_equal_approx(preview.power_after.log10() - preview.power_before.log10(), log(3.0) / log(10.0)) and
		_game.ascend("blood").ok and _game._runtime.refinement("blood", 1) == 1.5, "Reactivation after one Ascension")
	_state.awakening.reset_lower_cycle(_state.resonance_links)
	_check(_state.awakening.ranks.is_empty(), "Ranks cleared by lower reset")
	_game.free()


func _numeric() -> void:
	_start(6, 4)
	_state.economy.essence = BigNumber.parse("1e27")
	var old := _game.preview_rebirth()
	_state.economy.essence = BigNumber.parse("1e28")
	_check(_game.rebirth(old).error_code == CODE.STALE_QUOTE and not _game.rebirth().ok, "Changed reward band")
	_state.economy.soul_shards = BigNumber.parse("1e200")
	_check(_game.preview_awakening(ACTION.RANK, "blood").error_code == CODE.NUMERIC_LIMIT
		and _game.preview_rebirth().error_code == CODE.NUMERIC_LIMIT, "Unrepresentable wallet delta")
	_state.economy.soul_shards = BigNumber.new()
	_check(_game.preview_awakening(ACTION.RANK, "blood").error_code == CODE.INSUFFICIENT_SHARDS, "No debt")
	_state.rebirth_count = int(BigNumber.EXACT_FLOAT_LIMIT) - 1
	_check(_game.preview_rebirth().error_code == CODE.NUMERIC_LIMIT, "Counter limit")
	_game.free()


func _swap() -> void:
	_check(_game.confirm_awakening(_game.preview_awakening(ACTION.SWAP, "blood", "flame")).ok, "Swap")


func _buy(action: AwakeningQuote.Action, id: String, price: int) -> void:
	var quote := _game.preview_awakening(action, id)
	var expected := _state.economy.soul_shards.sub(BigNumber.parse(str(price)))
	_check(quote.ok and quote.price == price and _game.confirm_awakening(quote).ok and
		not _game.confirm_awakening(quote).ok and _state.economy.soul_shards.compare(expected) == 0, "Atomic " + id)


func _reward(quote: RebirthQuote, amount: int) -> bool:
	return quote.ok and quote.reward.compare(BigNumber.parse(str(amount))) == 0


func _check(ok: bool, label: String) -> void:
	if not ok:
		_failures.append("Awakening: " + label)
