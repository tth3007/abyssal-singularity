class_name GameManagerNode
extends Node

signal state_changed
signal offline_progress(fraction: float)
signal offline_completed(seconds: int, essence_gained: Dictionary)
signal save_failed(code: SaveResult.Code)

var _saves: SaveService
var _clock: OfflineClock
var _job: GameCatchUp
var _blocked := false
var _paused := false
var _since_save := 0.0

var _runtime: GameRuntime
var _state: GameState
var _catalog: ConfigCatalog
var _purchases: RunePurchaseHandler
var _mutating: bool = false


func start(
		runtime: GameRuntime, state: GameState, catalog: ConfigCatalog,
		purchases: RunePurchaseHandler, saves: SaveService = null, clock: OfflineClock = null
) -> void:
	if is_started() or runtime == null:
		return
	_runtime = runtime
	_state = state
	_catalog = catalog
	_purchases = purchases
	_saves = saves
	_clock = clock if clock != null else OfflineClock.new(catalog.offline, 0)
	if saves != null and clock != null and clock.checkpoint >= 0:
		_begin_offline()
	set_process(true)


func is_started() -> bool:
	return _runtime != null


func snapshot() -> Dictionary:
	return _runtime.snapshot() if is_started() else {}


func buy_rune(id: String) -> PurchaseResult:
	if not _can_mutate():
		return _unavailable()
	var rune: RuneState = _state.runes.get(id)
	if rune == null:
		return _unknown_rune()
	if rune.unlocked:
		return PurchaseResult.new(PurchaseResult.Code.ALREADY_UNLOCKED, "Rune is already unlocked.")
	if not _state.economy.spend_essence(_catalog.rune(id).unlock_cost):
		return PurchaseResult.new(PurchaseResult.Code.INSUFFICIENT_ESSENCE, "Insufficient Essence.")
	rune.unlocked = true
	_publish_purchase()
	return PurchaseResult.new(PurchaseResult.Code.OK)


func buy_levels(id: String, mode: String) -> PurchaseResult:
	if not _can_mutate():
		return _unavailable()
	var rune: RuneState = _state.runes.get(id)
	if rune == null:
		return _unknown_rune()
	if not rune.unlocked:
		return PurchaseResult.new(PurchaseResult.Code.LOCKED, "Rune is locked.")
	var quote := _purchases.quote_levels(
		mode, rune.level, rune.ascension, _catalog.rune(id).base_upgrade_cost, _state.economy.essence
	)
	if not quote.result.ok:
		return quote.result
	if not _state.economy.spend_essence(quote.cost):
		return PurchaseResult.new(PurchaseResult.Code.NUMERIC_LIMIT, "Essence debit failed.")
	rune.level += quote.result.levels_bought
	_publish_purchase()
	return quote.result


func _can_mutate() -> bool:
	return is_started() and not _mutating and not _runtime.has_failed() \
			and not _paused and not _blocked and _job == null


func _publish_purchase() -> void:
	_mutating = true
	state_changed.emit()
	_mutating = false


func _unavailable() -> PurchaseResult:
	return PurchaseResult.new(PurchaseResult.Code.UNAVAILABLE, "Game cannot accept purchases.")


func _unknown_rune() -> PurchaseResult:
	return PurchaseResult.new(PurchaseResult.Code.UNKNOWN_RUNE, "Unknown Rune.")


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
	var status := _saves.save_game(_job.state, _job.target, _job.runtime.simulation_remainder())
	if status != SaveResult.Code.SAVED:
		_abort_offline(status)
		return
	var seconds := _job.seconds
	_clock.checkpoint = _job.target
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
	if not is_started() or _mutating:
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
