extends RefCounted

const CODE := ProgressionResult.Code
const NOW := 3000
const FIXTURES := preload("res://scripts/core/qa/qa_fixtures.gd")

var _failures := PackedStringArray()
var _catalog: ConfigCatalog
var _codec: SaveCodec
var _directory: String


func run(directory: String) -> PackedStringArray:
	_directory = directory
	_catalog = ConfigService.new().load_catalog("res://data", true)
	_codec = SaveCodec.new(_catalog, GameBootstrap.create_pricing(_catalog))
	var fixture := _state_at(10)
	for invalid: Array in [["khoi_nguyen"], ["huyet_no", "huyet_no"], ["than_pha"], ["bogus"]]:
		fixture.talents.assign(invalid)
		_check(_codec.decode(_v2(fixture)).state == null, "Reject invalid talent allocation")
	_unlock_and_quotes()
	_crossings_and_offline()
	_modifiers()
	return _failures


func _unlock_and_quotes() -> void:
	for row: Array in [[9, 0, 0], [10, 0, 3], [14, 0, 3], [15, 0, 4], [40, 0, 9], [55, 0, 12], [100, 0, 12],
			[0, 1, 4], [9, 1, 4], [10, 1, 4], [15, 2, 6], [0, 9, 12], [10, 10, 12]]:
		_check(_catalog.talents.budget(row[0], row[1]) == row[2], "Exact point budget at TS%d after %d Breakthroughs" % [row[0], row[1]])
	var state := FIXTURES.scenario(_catalog, "ts9-boundary")
	state.rebirth_count = 40
	state.runes.blood.mastery = BigNumber.parse("1e4")
	state.runes.blood.mastery_lifetime = BigNumber.parse("2e4")
	_write(SaveService.MAIN, _codec.encode(state, NOW, 0.125))
	var game := _boot(NOW)
	_check(game.preview_talent("purchase", "huyet_no").error_code == CODE.LOCKED
		and game.mastery_detail("blood").is_empty(), "TS9 stays locked with lifetime TS40")
	_check(game.rebirth(game.preview_rebirth()).ok and game.snapshot().awakening.ts == 10
		and game.snapshot().rebirth_count == 41 and game.mastery_detail("blood").bonus == 0.1
		and game.snapshot().runes.blood.mastery_lifetime == BigNumber.parse("2e4").serialize(),
		"TS9→10 unlocks once and preserves both Mastery counters")
	var first := game.preview_talent("purchase", "huyet_no")
	for id: String in ["huyet_no", "thoi_luu", "tu_hon", "khac_an"]:
		_check(game.preview_talent("purchase", id).ok, "TS10 offers the first node of each branch")
	_check(game.ui_snapshot("x1", "talent").talent.available == 3
		and game.preview_talent("purchase", "cuong_nang").error_code == CODE.LOCKED
		and game.preview_talent("purchase", "missing").error_code == CODE.INVALID_TARGET, "Enforce exact prerequisites")
	var before := game.snapshot()
	var commits: Array[int] = []
	game.state_changed.connect(func() -> void: commits.append(1))
	_write(SaveService.TEMP, "occupied")
	_check(game.confirm_talent(first).error_code == CODE.SAVE_FAILED and game.snapshot() == before and commits.is_empty(),
		"Failed purchase save keeps progression and does not publish")
	DirAccess.remove_absolute(_directory.path_join(SaveService.TEMP))
	_check(game.confirm_talent(first).ok and game.confirm_talent(first).error_code == CODE.STALE_QUOTE
		and commits.size() == 1, "Purchase and retry commit once")
	_check(game.confirm_talent(game.preview_talent("purchase", "cuong_nang")).ok
		and game.confirm_talent(game.preview_talent("purchase", "thien_pha")).ok
		and game.preview_talent("purchase", "than_pha").error_code == CODE.INSUFFICIENT_POINTS, "Spend one point up to budget")
	game.free()
	game = _boot(NOW)
	_check(game.ui_snapshot("x1", "talent").talent.available == 0 and game.confirm_talent(first).error_code == CODE.STALE_QUOTE,
		"Reload preserves spent points and stale revision")
	var refund := game.preview_talent("respec")
	before = game.snapshot()
	_write(SaveService.TEMP, "occupied")
	_check(game.confirm_talent(refund).error_code == CODE.SAVE_FAILED and game.snapshot() == before, "Failed respec save retains build")
	DirAccess.remove_absolute(_directory.path_join(SaveService.TEMP))
	_check(game.confirm_talent(refund).ok and game.confirm_talent(refund).error_code == CODE.STALE_QUOTE
		and game.ui_snapshot("x1", "talent").talent.available == 3, "Respec returns points exactly once")
	game.free()
	game = _boot(NOW)
	_check(game.ui_snapshot("x1", "talent").talent.available == 3 and not game.preview_talent("respec").ok,
		"Reload retains final respec")
	game.free()
	_cleanup()


func _crossings_and_offline() -> void:
	var state := _state_at(10)
	state.runes.blood.phase = 0.975
	state.runes.blood.mastery = BigNumber.parse("499")
	_write(SaveService.MAIN, _v2(state))
	var restored := _codec.decode(_v2(state)).state
	var online := GameBootstrap.create_runtime(_catalog, restored, 0.125)
	online.advance(0.25)
	_check(online.last_credit.compare(BigNumber.parse("0.175")) == 0
		and online.mastery_bonus("blood") == 0.05, "499→500 uses the old tier for its completing tick")
	online.advance(10.0)
	_check(online.last_credit.compare(BigNumber.parse("0.18375")) == 0,
		"The next completed cycle uses +5% once")
	_cleanup()
	state.runes.blood.phase = 0.0
	state.soul_upgrades.speed = 200000000
	_write(SaveService.MAIN, _v2(state))
	restored = _codec.decode(_v2(state)).state
	online = GameBootstrap.create_runtime(_catalog, restored, 0.125)
	online.advance(0.25)
	_check(online.last_credit.compare(BigNumber.parse("7000000.175")) == 0
		and restored.runes.blood.mastery.compare(BigNumber.parse("1000499")) == 0
		and online.mastery_bonus("blood") == 0.2, "Large batch crosses all tiers with old gain")
	online.advance(0.25)
	_check(online.last_credit.compare(BigNumber.parse("8400000.21")) == 0, "Next batch uses highest +20% only")
	online.advance(0.5)
	var game := _boot(NOW + 1)
	_check(game.is_catching_up() and not game.preview_talent("purchase", "huyet_no").ok,
		"Catch-up locks talent commands")
	game._process(0.0)
	_check(game.snapshot().runes == online.snapshot().runes and game.cycle_presentation_remainder() == 0.125
		and game._state.economy.essence.compare(BigNumber.parse("28000000.7")) == 0
		and game._state.economy.essence.compare(restored.economy.essence) < 0,
		"One offline batch preserves cycles and remainder without retroactive Mastery")
	game.free()
	_cleanup()


func _modifiers() -> void:
	var state := _state_at(40)
	state.talents = ["huyet_no", "cuong_nang", "thien_pha", "than_pha",
		"thoi_luu", "gia_toc", "thoi_vuc", "vinh_hang"]
	state.runes.blood.mastery = BigNumber.parse("1e6")
	state.awakening.ranks.blood = 3
	state.resonance_links = ["blood_flame"]
	state.runes.flame.unlocked = true
	var runtime := GameBootstrap.create_runtime(_catalog, state)
	var links := runtime.resonance_bonuses()
	var talent := runtime.talent_bonuses(links)
	_check(is_equal_approx(runtime.gain_factor("blood", 1, runtime.soul_bonuses(), links, talent), 4.0 * 1.85 * 1.3 * 1.2),
		"Gain uses Resonance, additive talent nodes, refinement, and mastery in separate buckets")
	_check(is_equal_approx(talent.gain_for(0), 1.6) and is_equal_approx(talent.speed_for(14.999), 1.45)
		and is_equal_approx(talent.speed_for(15.0), 1.70),
		"Gain and speed capstones apply at exact boundaries")
	state.talents = ["thoi_luu", "tu_hon", "nhiep_hon", "van_hon", "luan_hoi",
		"khac_an", "hu_khong_phap", "thien_luat", "thien_luat_vo_cuc"]
	_check(_catalog.talents.quote(40, 0, 0, state.talents, "purchase", "huyet_no").error_code == CODE.INSUFFICIENT_POINTS,
		"TS40 blocks a tenth node even when its prerequisite is met")
	var band := _catalog.talents.effects(state.talents, 5, 1)
	var capped := _catalog.talents.effects(state.talents, 6, 3)
	_check(is_equal_approx(band.soul, 1.75) and is_equal_approx(capped.soul, 2.0)
		and is_equal_approx(band.exponent, 0.011) and is_equal_approx(capped.exponent, 0.013),
		"Soul capstone uses open runes and exponent caps its active pair contribution")
	var game := GameManagerNode.new()
	state.runes.blood.level = GameBootstrap.create_pricing(_catalog).level_cap(0)
	GameBootstrap.start_with_catalog(game, _catalog, state)
	_check(game.ascend("blood").ok and game.snapshot().runes.blood.mastery == BigNumber.parse("1e6").serialize()
		and game.snapshot().runes.blood.mastery_lifetime == BigNumber.parse("1e6").serialize(),
		"Ascension preserves cycle and lifetime counters")
	state.economy.essence = BigNumber.parse("1e335")
	state.awakening.purchased_pairs = ["shadow_soul"]
	state.awakening.purchased_forms = ["ngung_hon"]
	state.awakening.selected = "ngung_hon"
	state.awakening.slots = _catalog.awakening.forms.ngung_hon.slots.duplicate()
	state.resonance_links = ["shadow_soul"]
	for rune: RuneState in state.runes.values():
		rune.unlocked = true
		rune.ascension = 5
	var rebirth := game.preview_rebirth()
	_check(rebirth.ok and rebirth.reward.compare(BigNumber.parse("88")) == 0
		and game.rebirth(rebirth).ok and game.snapshot().awakening.ts == 41
		and game.ui_snapshot("x1", "talent").talent.owned.size() == 9,
		"Rebirth pays 22 × 2 × 2 once, without a pair or form bonus, and preserves the build")
	game.free()


func _state_at(ts: int) -> GameState:
	var state := GameBootstrap.create_state(_catalog)
	state.rebirth_count = 40
	state.awakening.ts = ts
	return state


func _v2(state: GameState) -> String:
	return _codec.encode(state, NOW, 0.125)


func _boot(now: int) -> GameManagerNode:
	var game := GameManagerNode.new()
	var status := GameBootstrap.start_from_storage(game, _catalog, _directory, func() -> int: return now)
	_check(status == SaveResult.Code.LOADED, "AS-013 fixture loads via production bootstrap")
	return game


func _write(name: String, value: String) -> void:
	var file := FileAccess.open(_directory.path_join(name), FileAccess.WRITE)
	file.store_string(value)
	file.close()


func _cleanup() -> void:
	for name: String in [SaveService.MAIN, SaveService.TEMP, SaveService.BACKUP]:
		var path := _directory.path_join(name)
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)
