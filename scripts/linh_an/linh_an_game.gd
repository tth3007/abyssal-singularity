class_name LinhAnGame
extends RefCounted

## One synchronous owner. Consumers read state and send intents, never edit balances.
var state: LinhAnState
var _config: LinhAnConfig
var _prices: Dictionary[String, LinhAnPrices] = {}
var _one := BigDecimal.parse("1")
var _half := BigDecimal.parse("0.5")
var _fractions := {25: BigDecimal.parse("0.25"), 50: _half, 100: _one}


func _init(config: LinhAnConfig) -> void:
	_config = config
	state = LinhAnState.new(config)
	for definition in config.sigils:
		_prices[definition.id] = LinhAnPrices.new(definition)


## Caller supplies only active play time. No wall clock, offline policy or frame rounding.
func advance_ms(elapsed: int) -> bool:
	if elapsed <= 0 or not state.is_valid(_config):
		return false
	for definition in _config.sigils:
		var row := state.sigils[definition.id]
		if row.level == 0:
			break
		var period := definition.cycle_seconds * 1000
		# Split first so even INT64_MAX + an existing phase cannot overflow.
		@warning_ignore("integer_division")
		var cycles := elapsed / period
		row.phase_ms += elapsed % period
		if row.phase_ms >= period:
			cycles += 1
			row.phase_ms -= period
		if cycles > 0:
			var output := BigDecimal.parse(str(row.output()))
			row.stones = row.stones.add(output.multiply(BigDecimal.parse(str(cycles))))
	return true


## Availability at quote time. apply_* always re-quotes against live state.
static func can(quote: LinhAnQuote) -> bool:
	return quote != null and quote.can_apply


func quote_upgrade(id: String, mode: int) -> LinhAnQuote:
	if mode not in LinhAnState.BUY_MODES or not _is_open(id):
		return null
	var row := state.sigils[id]
	if row.level == row.cap():
		return null
	var quote := LinhAnQuote.new()
	if mode == LinhAnState.BUY_MAX:
		quote.levels = _prices[id].affordable(row.level, row.cap(), state.essence)
	else:
		quote.levels = mini(mode, row.cap() - row.level)
	if quote.levels > 0:
		quote.cost = _prices[id].cost(row.level, quote.levels)
		quote.can_apply = quote.has_funds(state)
	return quote


func apply_upgrade(id: String, mode: int) -> bool:
	var quote := quote_upgrade(id, mode)
	if not _commit(quote):
		return false
	state.sigils[id].level += quote.levels
	return true


func quote_unlock(id: String) -> LinhAnQuote:
	if not state.is_valid(_config):
		return null
	var next := _next_locked()
	if next == null or next.id != id:
		return null
	var quote := LinhAnQuote.new()
	quote.cost = next.unlock_essence
	for definition in _config.sigils:
		if definition.id == id:
			break
		quote.stones[definition.id] = next.unlock_stones_each_prior
	quote.can_apply = quote.has_funds(state)
	return quote


func apply_unlock(id: String) -> bool:
	if not _commit(quote_unlock(id)):
		return false
	state.sigils[id].level = 1
	return true


func quote_ascension(id: String) -> LinhAnQuote:
	if not _is_open(id) or not state.sigils[id].at_ascension():
		return null
	var row := state.sigils[id]
	var quote := LinhAnQuote.new()
	quote.cost = _prices[id].ascension(row.level)
	quote.stones[id] = row.ascension_stones()
	quote.can_apply = quote.has_funds(state)
	return quote


func apply_ascension(id: String) -> bool:
	if not _commit(quote_ascension(id)):
		return false
	state.sigils[id].ascensions += 1
	return true


func set_percent(percent: int) -> bool:
	if percent not in LinhAnState.PERCENTS or percent == state.percent or not state.is_valid(_config):
		return false
	state.percent = percent
	return true


func set_keep(enabled: bool) -> bool:
	if enabled == state.keep or not state.is_valid(_config):
		return false
	state.keep = enabled
	return true


func quote_exchange(id: String) -> LinhAnQuote:
	if not _is_open(id):
		return null
	var quote := LinhAnQuote.new()
	_add_exchange(quote, _config.find_sigil(id), _next_locked())
	return quote


func apply_exchange(id: String) -> bool:
	return _commit(quote_exchange(id))


func quote_exchange_all() -> LinhAnQuote:
	if not state.is_valid(_config):
		return null
	var quote := LinhAnQuote.new()
	var next := _next_locked()
	for definition in _config.sigils:
		if definition == next:
			break
		_add_exchange(quote, definition, next)
	return quote


func apply_exchange_all() -> bool:
	return _commit(quote_exchange_all())


func _add_exchange(quote: LinhAnQuote, definition: SigilDefinition, next: SigilDefinition) -> void:
	var id := definition.id
	var row := state.sigils[id]
	var reserve := BigDecimal.new()
	if state.keep:
		if next != null:
			reserve = next.unlock_stones_each_prior
		if row.at_ascension():
			reserve = reserve.add(row.ascension_stones())
	var multiplier := BigDecimal.parse(str(2 + row.ascensions)).multiply(_half)
	var rate := definition.exchange_rate.multiply(multiplier)
	var converted := BigDecimal.new()
	if row.stones.compare(reserve) > 0:
		var available := row.stones.subtract(reserve)
		converted = available.multiply(_fractions[state.percent]).divide_floor(_one)
		if converted.compare(_one) < 0:
			converted = _one
		quote.gain = quote.gain.add(converted.multiply(rate))
		quote.can_apply = true
	quote.reserves[id] = reserve
	quote.rates[id] = rate
	quote.stones[id] = converted


func _is_open(id: String) -> bool:
	return state.is_valid(_config) and state.sigils.has(id) and state.sigils[id].level > 0


func _next_locked() -> SigilDefinition:
	for definition in _config.sigils:
		if state.sigils[definition.id].level == 0:
			return definition
	return null


## Only freshly calculated quotes reach here. Stage all debits before publishing
## anything. No signal, callback or await until the caller finishes its level change.
func _commit(quote: LinhAnQuote) -> bool:
	if not can(quote):
		return false
	var essence := state.essence.subtract(quote.cost)
	if essence == null:
		return false
	var remaining: Dictionary[String, BigDecimal] = {}
	for id in quote.stones:
		remaining[id] = state.sigils[id].stones.subtract(quote.stones[id])
		if remaining[id] == null:
			return false
	state.essence = essence.add(quote.gain)
	for id in remaining:
		state.sigils[id].stones = remaining[id]
	return true


## A transaction can reuse computed prices. Only the player state is speculative.
func staged_copy() -> LinhAnGame:
	var copy := LinhAnGame.new(_config)
	copy.state = state.snapshot(_config)
	copy._prices = _prices
	return copy


func prewarm_prices() -> void:
	for id in state.sigils:
		var row := state.sigils[id]
		if row.level > 0:
			_prices[id].cost(1, mini(row.cap(), LinhAnPrices.LAST_LEVEL - 1))
