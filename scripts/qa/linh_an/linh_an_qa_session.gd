class_name LinhAnQaSession
extends LinhAnSession

## A QA build plays and tests on one normal, persisted QA session.
## Only developer intents below are special; regular transactions and offline
## resume still use LinhAnSession/LinhAnGame. No file or gameplay-rule bypass.
func _init(config: LinhAnConfig, clock: SessionClock, store: LinhAnQaStore) -> void:
	super(config, clock, store)


func set_essence(value: String) -> bool:
	var amount := BigDecimal.parse(value)
	if amount == null:
		return _qa_fail("Invalid QA essence")
	return _qa_commit(func(candidate: LinhAnGame) -> bool:
		candidate.state.essence = amount
		return true
	)


func set_stones(id: String, value: String) -> bool:
	var amount := BigDecimal.parse(value)
	if amount == null:
		return _qa_fail("Invalid QA stone balance")
	return _qa_commit(func(candidate: LinhAnGame) -> bool:
		var row: LinhAnState.Sigil = candidate.state.sigils.get(id)
		if row == null or row.level == 0:
			return false
		row.stones = amount
		return true
	)


## The whole wallet can be applied in one durable transaction. Missing,
## unknown or malformed rows fail closed; locked stones must still be zero.
func set_wallet(essence: String, balances: Dictionary) -> bool:
	var amount := BigDecimal.parse(essence)
	if amount == null or balances.size() != _config.sigils.size():
		return _qa_fail("Invalid QA wallet")
	return _qa_commit(func(candidate: LinhAnGame) -> bool:
		candidate.state.essence = amount
		for id in candidate.state.sigils:
			var stones := BigDecimal.parse(balances.get(id))
			if stones == null:
				return false
			candidate.state.sigils[id].stones = stones
		return true
	)


## Progress can be edited independently of money, but must remain a valid R3
## prefix with correct minimum/maximum level for the chosen ascension count.
## A new row starts with zero phase and stones. Only Reset QA relocks a row.
func set_progress(id: String, level: int, ascensions: int) -> bool:
	var result := _qa_commit(func(candidate: LinhAnGame) -> bool:
		var row: LinhAnState.Sigil = candidate.state.sigils.get(id)
		if row == null or level < 1:
			return false
		candidate.state.broken_seals = 0
		row.claimed = 0
		row.level = level
		row.ascensions = ascensions
		return true
	)
	if result:
		_game.prewarm_prices()
	return result


## Quick, non-destructive QA scenarios. The first opens only still-locked
## rows. The second brings Kim to its current cap and tops up exactly its
## current domain quote; existing higher balances and other rows are retained.
func open_all_sigils() -> bool:
	var result := _qa_commit(func(candidate: LinhAnGame) -> bool:
		candidate.state.broken_seals = 0
		for row: LinhAnState.Sigil in candidate.state.sigils.values():
			if row.level == 0:
				row.level = 1
		return true
	)
	if result:
		_game.prewarm_prices()
	return result


func prepare_kim_ascension() -> bool:
	var result := _qa_commit(func(candidate: LinhAnGame) -> bool:
		var row := candidate.state.sigils[_config.initial_sigil]
		if row.ascensions >= LinhAnState.MAX_ASCENSIONS:
			return false
		candidate.state.broken_seals = 0
		row.claimed = 0
		row.level = row.cap()
		var quote := candidate.quote_ascension(row.id)
		if quote == null:
			return false
		if candidate.state.essence.compare(quote.cost) < 0:
			candidate.state.essence = quote.cost
		var required: BigDecimal = quote.stones[row.id]
		if row.stones.compare(required) < 0:
			row.stones = required
		return true
	)
	if result:
		_game.prewarm_prices()
	return result


## GM advances production once, not a simulated sequence of purchases.
func advance_online_ms(elapsed: int) -> bool:
	if elapsed <= 0:
		return _qa_fail("Invalid QA elapsed time")
	return _qa_commit(func(candidate: LinhAnGame) -> bool: return candidate.advance_ms(elapsed))


## Feed a synthetic previous UTC to the ordinary session activation path. It
## uses the same 8-hour clamp, phase carry, durable receipt (R6), and save
## timestamp as a real resume. No change to the machine clock.
func simulate_offline_ms(elapsed: int) -> bool:
	if elapsed <= 0:
		return _qa_fail("Invalid QA offline duration")
	var now := _clock.utc_ms()
	if now < 0 or now > LinhAnSave.MAX_UTC_MS or elapsed > now:
		return _qa_fail("Invalid QA UTC boundary")
	var candidate := _qa_candidate(_clock.elapsed_ms())
	if candidate == null:
		return false
	return _activate(candidate, now - elapsed, now)


## The UI must confirm the reset. No deletion: write the same schema-3 initial
## state through the store's atomic commit and retain the usual backup.
func reset_qa() -> bool:
	var result := _qa_commit(func(candidate: LinhAnGame) -> bool:
		candidate.state = LinhAnState.new(_config)
		return true
	)
	if result:
		# A reset must not display a receipt belonging to the previous QA state.
		_offline_result = null
	return result


## The real session settles foreground before a normal transaction. For a QA
## edit, settle on a detached candidate so even invalid input or failed I/O
## cannot publish a modified snapshot or advance the live monotonic boundary.
func _qa_candidate(boundary: int) -> LinhAnGame:
	var qa_store := _store as LinhAnQaStore
	if paused or _game == null or qa_store == null or not qa_store.qa_path_valid():
		_qa_fail("QA session unavailable")
		return null
	if boundary < _last_tick or not _game.state.is_valid(_config):
		_qa_fail("Invalid QA session state")
		return null
	var candidate := _game.staged_copy()
	if boundary > _last_tick and not candidate.advance_ms(boundary - _last_tick):
		_qa_fail("Invalid QA foreground tick")
		return null
	return candidate


func _qa_commit(intent: Callable) -> bool:
	var boundary := _clock.elapsed_ms()
	var candidate := _qa_candidate(boundary)
	if candidate == null:
		return false
	if not intent.call(candidate) or not candidate.state.is_valid(_config):
		return _qa_fail("QA edit violates Linh An state")
	if not _save(candidate, _clock.utc_ms()):
		return false
	_last_tick = boundary
	_next_checkpoint = boundary + CHECKPOINT_MS
	return true


func _qa_fail(reason: String) -> bool:
	error = reason
	return false
