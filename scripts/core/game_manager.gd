class_name GameManagerNode
extends Node

signal state_changed
signal save_failed(code: SaveResult.Code)

var _saves: SaveService
var _since_save := 0.0

var _runtime: GameRuntime
var _state: GameState
var _catalog: ConfigCatalog
var _purchases: RunePurchaseHandler
var _mutating: bool = false


func start(
		runtime: GameRuntime, state: GameState, catalog: ConfigCatalog,
		purchases: RunePurchaseHandler, saves: SaveService = null
) -> void:
	if is_started() or runtime == null:
		return
	_runtime = runtime
	_state = state
	_catalog = catalog
	_purchases = purchases
	_saves = saves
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
	return is_started() and not _mutating and not _runtime.has_failed()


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
	_mutating = true
	var now := int(Time.get_unix_time_from_system())
	var status := _saves.save_game(_state, now, _runtime.simulation_remainder())
	if status != SaveResult.Code.SAVED:
		push_warning("Save failed: " + SaveResult.Code.keys()[status])
		save_failed.emit(status)
	_since_save = 0.0
	_mutating = false
	return status


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()


func _ready() -> void:
	set_process(is_started())


func _process(delta: float) -> void:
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
