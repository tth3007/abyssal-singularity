class_name GameManagerNode
extends Node

signal state_changed
signal rune_ascended(id: String, ascension: int)
signal rebirth_completed(reward: Dictionary)
signal offline_progress(fraction: float)
signal offline_completed(seconds: int, essence_gained: Dictionary)
signal save_failed(code: SaveResult.Code)

var _saves: SaveService
var _clock: OfflineClock
var _job: GameCatchUp
var _blocked := false
var _paused := false
var _parked := false
var _returning := false
var _since_save := 0.0
var offline_matter := 0
var _runtime: GameRuntime
var _state: GameState
var _catalog: ConfigCatalog
var _purchases: RunePurchaseHandler
var _progression: GameProgression
var _mutating: bool = false


func start(
		runtime: GameRuntime, state: GameState, catalog: ConfigCatalog,
		purchases: RunePurchaseHandler, saves: SaveService = null, clock: OfflineClock = null,
		progression: GameProgression = null
) -> void:
	if is_started() or runtime == null:
		return
	_runtime = runtime
	_state = state
	_catalog = catalog
	_purchases = purchases
	_progression = progression
	_saves = saves
	_clock = clock if clock != null else OfflineClock.new(catalog.offline, 0)
	if saves != null and clock != null and clock.checkpoint >= 0:
		_begin_offline()
	set_process(true)


func is_started() -> bool:
	return _runtime != null


func snapshot() -> Dictionary:
	return _runtime.snapshot() if is_started() else {}


func ui_catalog() -> Dictionary:
	return GameUiQueries.catalog(_catalog) if is_started() else {}


# Read-only frame time for the selected Rune panel. Negative means simulation is unavailable.
func cycle_presentation_remainder() -> float:
	return _runtime.simulation_remainder() if _is_active() else -1.0


func _is_active() -> bool:
	return is_started() and not _paused and not _blocked and _job == null and not _runtime.has_failed()


func ui_snapshot(mode: String, section: String) -> Dictionary:
	if not is_started():
		return {}
	return GameUiQueries.view(_catalog, _state, _runtime, _progression, _purchases, mode, section, _is_active())


func buy_rune(id: String) -> PurchaseResult:
	if not _can_mutate():
		return PurchaseResult.unavailable()
	if _state.revision_full():
		return PurchaseResult.new(PurchaseResult.Code.NUMERIC_LIMIT)
	var rune: RuneState = _state.runes.get(id)
	if rune == null:
		return PurchaseResult.unknown_rune()
	if rune.unlocked:
		return PurchaseResult.new(PurchaseResult.Code.ALREADY_UNLOCKED, "Rune is already unlocked.")
	if not _state.economy.spend_essence(_catalog.rune(id).unlock_cost):
		return PurchaseResult.new(PurchaseResult.Code.INSUFFICIENT_ESSENCE, "Insufficient Essence.")
	rune.unlocked = true
	_publish_purchase()
	return PurchaseResult.new(PurchaseResult.Code.OK)


func buy_levels(id: String, mode: String) -> PurchaseResult:
	if not _can_mutate():
		return PurchaseResult.unavailable()
	if _state.revision_full():
		return PurchaseResult.new(PurchaseResult.Code.NUMERIC_LIMIT)
	var rune: RuneState = _state.runes.get(id)
	if rune == null:
		return PurchaseResult.unknown_rune()
	if not rune.unlocked:
		return PurchaseResult.new(PurchaseResult.Code.LOCKED, "Rune is locked.")
	var quote := _purchases.quote_levels(
		mode, rune.level, rune.ascension, _catalog.rune(id).base_upgrade_cost,
		_state.economy.essence, _runtime.level_cost_factor())
	if not quote.result.ok:
		return quote.result
	if not _state.economy.spend_essence(quote.cost):
		return PurchaseResult.new(PurchaseResult.Code.NUMERIC_LIMIT, "Essence debit failed.")
	rune.level += quote.result.levels_bought
	_publish_purchase()
	return quote.result


func preview_ascension(id: String) -> AscensionHandler.Preview:
	if not _can_preview_progression():
		return AscensionHandler.Preview.new(ProgressionResult.Code.UNAVAILABLE, "Progression is unavailable.")
	return _progression.preview_ascension(_state, _runtime, id)


func ascension_comparison(id: String) -> Dictionary:
	var quote := preview_ascension(id)
	if _progression == null:
		return {"ok": false, "error_code": quote.error_code, "before": {}, "after": {}}
	return _progression.ascension_comparison(_state, id, quote)


func ascend(id: String) -> ProgressionResult:
	if not _can_mutate():
		return ProgressionResult.unavailable()
	var quote := preview_ascension(id)
	if not quote.ok:
		return quote
	return _commit_progression(
		_progression.stage_ascension(_state, id, quote), quote, rune_ascended.emit.bind(id, quote.next_ascension)
	)


func preview_rebirth() -> RebirthQuote:
	if not _can_preview_progression():
		return RebirthQuote.new(ProgressionResult.Code.UNAVAILABLE, "Progression is unavailable.")
	return _progression.preview_rebirth(_state, _runtime)


func rebirth_comparison(quote: RebirthQuote = null) -> Dictionary:
	return GameUiQueries.rebirth_comparison(_state, _progression, quote if quote != null else preview_rebirth())


func rebirth(expected: RebirthQuote = null) -> ProgressionResult:
	if not _can_mutate():
		return ProgressionResult.unavailable()
	var quote := preview_rebirth()
	if _state.awakening != null and (expected == null or not expected.matches(quote)):
		return ProgressionResult.new(ProgressionResult.Code.STALE_QUOTE)
	if not quote.ok:
		return quote
	return _commit_progression(
		_progression.stage_rebirth(_state, quote), quote, rebirth_completed.emit.bind(quote.reward.serialize())
	)


func preview_breakthrough() -> BreakthroughQuote:
	if not _can_preview_progression() or _state.awakening == null:
		return BreakthroughQuote.new(ProgressionResult.Code.UNAVAILABLE)
	return _progression.preview_breakthrough(_state)


func breakthrough(expected: BreakthroughQuote) -> ProgressionResult:
	if not _can_mutate():
		return ProgressionResult.unavailable()
	var quote := preview_breakthrough()
	if expected == null or not quote.matches(expected):
		return ProgressionResult.new(ProgressionResult.Code.STALE_QUOTE)
	return _commit_progression(_progression.stage_breakthrough(_state, quote), quote)


func preview_purification(id: String) -> PurificationQuote:
	if not _can_preview_progression() or _state.awakening == null:
		return PurificationQuote.new(ProgressionResult.Code.UNAVAILABLE)
	return _catalog.purification.preview(_state.purification, _state.breakthroughs > 0,
		id, _state.dark_matter, _state.awakening.revision)


func buy_purification(expected: PurificationQuote) -> ProgressionResult:
	if not _can_mutate() or _state.awakening == null:
		return ProgressionResult.unavailable()
	if expected == null:
		return ProgressionResult.new(ProgressionResult.Code.STALE_QUOTE)
	var quote := preview_purification(expected.tier_id)
	if not quote.ok and not expected.ok:
		return quote
	if not quote.matches(expected):
		return ProgressionResult.new(ProgressionResult.Code.STALE_QUOTE)
	var staged := _progression.stage_purification(_state, quote)
	if staged == null:
		return ProgressionResult.new(ProgressionResult.Code.NUMERIC_LIMIT)
	return _commit_progression(staged, quote)


func preview_soul_upgrade(id: String) -> SoulShopHandler.Preview:
	if not _can_preview_progression():
		return SoulShopHandler.Preview.new(ProgressionResult.Code.UNAVAILABLE, "Progression is unavailable.")
	return _progression.shop.preview(_catalog.upgrade(id), _state.soul_upgrades.get(id, 0), _state.economy.soul_shards)


func buy_soul_upgrade(id: String) -> ProgressionResult:
	if not _can_mutate():
		return ProgressionResult.unavailable()
	var quote := preview_soul_upgrade(id)
	if not quote.ok:
		return quote
	return _commit_progression(_progression.stage_purchase(_state, id, quote), quote)


func set_resonance(links: Array[String]) -> ProgressionResult:
	if not _can_mutate() or _runtime.resonance == null:
		return ProgressionResult.unavailable()
	var status := _runtime.resonance.validate_change(links, _state.resonance_links,
		_state.unlocked_rune_ids(), _state.rebirth_count, _state.awakening)
	var result := ProgressionResult.new(status)
	if not result.ok or links == _state.resonance_links:
		return result
	var staged := _state.progression_copy()
	staged.resonance_links = links.duplicate()
	return _commit_progression(staged, result)


func preview_awakening(action: AwakeningQuote.Action, id: String, other: String = "") -> AwakeningQuote:
	if not _can_preview_progression() or _progression.awakening == null:
		return AwakeningQuote.new(ProgressionResult.Code.UNAVAILABLE)
	var rune: RuneState = _state.runes.get(id)
	var count := rune.ascension if rune != null and rune.unlocked else -1
	return _progression.awakening.preview(_state.awakening, _state.economy.soul_shards, count, action, id, other)


func confirm_awakening(expected: AwakeningQuote) -> ProgressionResult:
	if not _can_mutate() or expected == null or _state.awakening == null:
		return ProgressionResult.unavailable()
	var quote := preview_awakening(expected.action, expected.id, expected.other)
	if not expected.matches(quote):
		return ProgressionResult.new(ProgressionResult.Code.STALE_QUOTE)
	return _commit_progression(_progression.stage_awakening(_state, quote), quote)


func mastery_detail(id: String) -> Dictionary:
	return GameUiQueries.mastery_for(_catalog, _state, _runtime, id) if _is_active() else {}


func preview_talent(action: String, id: String = "") -> TalentQuote:
	if not _can_preview_progression() or _state.awakening == null:
		return TalentQuote.new(ProgressionResult.Code.UNAVAILABLE)
	return _catalog.talents.quote(_state.awakening.ts, _state.awakening.revision, _state.talents, action, id)


func confirm_talent(expected: TalentQuote) -> ProgressionResult:
	if not _can_mutate() or expected == null or _state.awakening == null:
		return ProgressionResult.unavailable()
	var quote := preview_talent(expected.action, expected.id)
	if not expected.matches(quote):
		return ProgressionResult.new(ProgressionResult.Code.STALE_QUOTE)
	return _commit_progression(_progression.stage_talent(_state, quote), quote)


func set_reduced_motion(enabled: bool) -> ProgressionResult:
	if not _can_mutate():
		return ProgressionResult.unavailable()
	var staged := _state.progression_copy()
	staged.reduced_motion = enabled
	return _commit_progression(staged, ProgressionResult.new(ProgressionResult.Code.OK))


func _can_preview_progression() -> bool:
	return _progression != null and _is_active()


func _commit_progression(staged: GameState, result: ProgressionResult, notify: Callable = Callable()) -> ProgressionResult:
	if _state.revision_full():
		return ProgressionResult.new(ProgressionResult.Code.NUMERIC_LIMIT)
	_mutating = true
	if _saves != null:
		var timestamp := _clock.now()
		var status := _saves.save_game(staged, timestamp, _runtime.simulation_remainder())
		if status != SaveResult.Code.SAVED:
			_report_failure(status)
			_mutating = false
			return ProgressionResult.new(ProgressionResult.Code.SAVE_FAILED, "Could not save progression.")
		_clock.checkpoint = timestamp
		_since_save = 0.0
	_state.commit_progression(staged)
	state_changed.emit()
	if notify.is_valid():
		notify.call()
	_mutating = false
	return result


func _can_mutate() -> bool:
	return not _mutating and _is_active()


func _publish_purchase() -> void:
	if _state.awakening != null:
		_state.awakening.revision += 1
	_mutating = true
	state_changed.emit()
	_mutating = false


func save_game() -> SaveResult.Code:
	if _saves == null or not _can_mutate():
		return SaveResult.Code.UNAVAILABLE
	var timestamp := _clock.now()
	_mutating = true
	# Even on a failed pause write, the live state already includes online
	# progress up to pause. A cold restart will use the older disk checkpoint.
	_clock.checkpoint = timestamp
	var status := _saves.save_game(_state, timestamp, _runtime.simulation_remainder())
	if status != SaveResult.Code.SAVED:
		_report_failure(status)
	_since_save = 0.0
	_mutating = false
	return status


func _report_failure(status: SaveResult.Code) -> void:
	push_warning("Save failed: " + SaveResult.Code.keys()[status])
	save_failed.emit(status)


func is_catching_up() -> bool:
	return _job != null


func retry_offline() -> void:
	if _blocked and not _paused and not _mutating:
		_begin_offline()


func _begin_offline() -> void:
	_blocked = false
	var pending := GameCatchUp.new(_clock, _state, _runtime, _catalog.game.tick_seconds)
	if pending.seconds > 0:
		_job = pending
		offline_progress.emit(0.0)


func _process_offline() -> void:
	var finished := _job.process_chunk()
	if _job.runtime.has_failed():
		_abort_offline(SaveResult.Code.INVALID_STATE)
		return
	if not finished:
		offline_progress.emit(_job.progress())
		return
	var gain := _job.state.economy.essence.sub(_state.economy.essence)
	if gain == null:
		_abort_offline(SaveResult.Code.INVALID_STATE)
		return
	var status := _saves.save_game(_job.state, _job.target, _job.runtime.simulation_remainder(), _returning)
	if status != SaveResult.Code.SAVED:
		_abort_offline(status)
		return
	var seconds := _job.seconds
	offline_matter = _job.state.dark_matter - _state.dark_matter
	_clock.checkpoint = _job.target
	_returning = false
	_state = _job.state
	_runtime = _job.runtime
	_since_save = 0.0
	_job = null
	offline_progress.emit(1.0)
	state_changed.emit()
	offline_completed.emit(seconds, gain.serialize())


func _abort_offline(status: SaveResult.Code) -> void:
	_job = null
	_blocked = true
	_report_failure(status)


func _notification(what: int) -> void:
	if not is_started() or _mutating or _parked:
		return
	match what:
		NOTIFICATION_APPLICATION_PAUSED:
			if _paused:
				return
			save_game()
			_paused = true
			_job = null
		NOTIFICATION_APPLICATION_RESUMED:
			if not _paused:
				return
			_paused = false
			if _saves != null:
				_begin_offline()
		NOTIFICATION_WM_CLOSE_REQUEST:
			save_game()


func _ready() -> void:
	set_process(is_started())


func _process(delta: float) -> void:
	if _job != null and not _mutating and not _paused:
		_mutating = true
		_process_offline()
		_mutating = false
		return
	if not _can_mutate():
		return
	_mutating = true
	var committed := _runtime.advance(delta)
	if committed > 0:
		state_changed.emit()
	if _runtime.has_failed():
		set_process(false)
		push_error("Game simulation stopped after a tick could not be committed.")
	_mutating = false
	if _saves != null and is_finite(delta) and delta > 0.0:
		_since_save += delta
		if _since_save >= _catalog.game.autosave_seconds:
			save_game()
