class_name LinhAnSession
extends RefCounted

const OFFLINE_LIMIT_MS := 28_800_000
const CHECKPOINT_MS := 30_000

var error := ""
var save_error := "" # Latches until a successful durable write.
var _offline_result: LinhAnOfflineResult
var paused := false
var _clock: SessionClock
var _config: LinhAnConfig
var _store: LinhAnStore
var _game: LinhAnGame
var _last_tick: int
var _next_checkpoint: int
var _pause_utc: int


func _init(config: LinhAnConfig, clock: SessionClock, store: LinhAnStore) -> void:
	_config = config
	_clock = clock
	_store = store


func start() -> bool:
	if _game != null:
		return false
	var record := _store.read()
	if not _store.error.is_empty():
		error = _store.error
		return false
	var candidate := LinhAnGame.new(_config)
	if record != null:
		candidate.state = record.state
	candidate.prewarm_prices()
	var now := _clock.utc_ms()
	return _activate(candidate, record.saved_utc_ms if record != null else now, now)


func snapshot() -> LinhAnState:
	return _game.state.snapshot(_config) if _game != null else null


## Quotes use the authoritative domain/cache. A quote is a preview only.
func quote(action: String, id: String = "", selection: int = 1) -> LinhAnQuote:
	if _game == null or paused:
		return null
	match action:
		"upgrade": return _game.quote_upgrade(id, selection)
		"ascend": return _game.quote_ascension(id)
		"unlock": return _game.quote_unlock(id)
		"claim": return _game.quote_claim()
		"exchange": return _game.quote_exchange(id)
		"exchange_all": return _game.quote_exchange_all()
	return null


func buy_mode() -> int:
	return _game.state.buy_mode if _game != null else 1


## The UI takes this receipt at most once; the reward is already in the save.
func take_offline_result() -> LinhAnOfflineResult:
	var result := _offline_result
	_offline_result = null
	return result


func tick() -> bool:
	if paused or _game == null:
		return true
	if not _advance():
		return false
	if _last_tick < _next_checkpoint:
		return true
	# On I/O failure also bound retries. Never hammer storage every frame.
	_next_checkpoint = _last_tick + CHECKPOINT_MS
	return _save(_game, _clock.utc_ms())


func suspend() -> bool:
	if paused or _game == null:
		return true
	if not _advance():
		return false
	paused = true
	_pause_utc = _clock.utc_ms()
	return _save(_game, _pause_utc)


func resume() -> bool:
	if not paused:
		return true
	return _activate(_game.staged_copy(), _pause_utc, _clock.utc_ms())


func _activate(candidate: LinhAnGame, previous: int, now: int) -> bool:
	if now < 0 or now > LinhAnSave.MAX_UTC_MS or previous < 0 or previous > LinhAnSave.MAX_UTC_MS:
		error = "Invalid UTC clock"
		return false
	var elapsed := clampi(now - previous, 0, OFFLINE_LIMIT_MS)
	var boundary := _clock.elapsed_ms()
	var before: Dictionary[String, BigDecimal] = {}
	for id in candidate.state.sigils:
		before[id] = candidate.state.sigils[id].stones
	if elapsed > 0 and not candidate.advance_ms(elapsed):
		error = "Invalid offline state"
		return false
	# Even a rollback or a partial cycle gets a new durable UTC marker.
	var receipt := LinhAnOfflineResult.new()
	receipt.elapsed_ms = elapsed
	for id in before:
		var gain := candidate.state.sigils[id].stones.subtract(before[id])
		if gain != null and gain.serialize() != "0":
			receipt.stones[id] = gain
	if not _save(candidate, now):
		return false
	# Never expose receipt (or staged wallet) before the store's commit point.
	_offline_result = receipt
	_last_tick = boundary
	_next_checkpoint = boundary + CHECKPOINT_MS
	paused = false
	return true


func _advance() -> bool:
	var now := _clock.elapsed_ms()
	if now < _last_tick or (now > _last_tick and not _game.advance_ms(now - _last_tick)):
		error = "Invalid foreground tick"
		return false
	_last_tick = now
	return true


func _save(candidate: LinhAnGame, now: int) -> bool:
	if not _store.write(candidate.state, now):
		error = _store.error
		save_error = error
		return false
	error = ""
	save_error = ""
	_game = candidate
	_next_checkpoint = _last_tick + CHECKPOINT_MS
	return true


## Settle foreground cycles at the old level. The intent itself never touches live state.
func _commit(intent: Callable) -> bool:
	if paused or _game == null or not _advance():
		return false
	error = ""
	var now := _clock.utc_ms()
	var candidate := _game.staged_copy()
	if not intent.call(candidate):
		return false
	return _save(candidate, now)


func upgrade(id: String) -> bool:
	return _commit(func(game: LinhAnGame) -> bool: return game.apply_upgrade(id, game.state.buy_mode))


func unlock(id: String, expected_seal: int) -> bool:
	return _commit(func(game: LinhAnGame) -> bool: return game.apply_unlock(id, expected_seal))


func claim(id: String, expected_milestone: int) -> bool:
	return _commit(func(game: LinhAnGame) -> bool: return game.apply_claim(id, expected_milestone))


func ascend(id: String) -> bool:
	return _commit(func(game: LinhAnGame) -> bool: return game.apply_ascension(id))


func exchange(id: String) -> bool:
	return _commit(func(game: LinhAnGame) -> bool: return game.apply_exchange(id))


func exchange_all() -> bool:
	return _commit(func(game: LinhAnGame) -> bool: return game.apply_exchange_all())


func set_focus(id: String) -> bool:
	# Invalid selections are no-ops even with a pending foreground tick.
	if _game == null or not _game.can_focus(id):
		return false
	return _commit(func(game: LinhAnGame) -> bool: return game.set_focus(id))


func set_percent(percent: int) -> bool:
	return _commit(func(game: LinhAnGame) -> bool: return game.set_percent(percent))


func set_keep(enabled: bool) -> bool:
	return _commit(func(game: LinhAnGame) -> bool: return game.set_keep(enabled))


func set_buy_mode(mode: int) -> bool:
	return _commit(func(game: LinhAnGame) -> bool:
		if mode not in LinhAnState.BUY_MODES or game.state.buy_mode == mode:
			return false
		game.state.buy_mode = mode
		return true
	)
