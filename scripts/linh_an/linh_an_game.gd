class_name LinhAnGame
extends RefCounted

## One synchronous owner. Consumers read state and send intents, never edit balances.
var state: LinhAnState
var _config: LinhAnConfig
var _prices: Dictionary[String, LinhAnPrices] = {}
var _visible_target := "" # Session-only, copied across staged commits.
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
	var bonus := state.production_bonus(_config)
	for definition in _config.sigils:
		var row := state.sigils[definition.id]
		if row.level == 0:
			break
		var period := definition.cycle_units()
		var speed := state.units_per_ms(row.id, _config)
		# Split elapsed first. Only the bounded remainder is scaled into phase
		# units. Each full block of period real ms contributes speed cycles.
		@warning_ignore("integer_division")
		var cycles := (elapsed / period) * speed
		var phase := row.phase_units + (elapsed % period) * speed
		@warning_ignore("integer_division")
		cycles += phase / period
		row.phase_units = phase % period
		if cycles > 0:
			var output := BigDecimal.parse(str(row.production(bonus)))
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
	quote.sigil_id = id
	quote.seal = state.broken_seals + 1
	quote.cost = BigDecimal.parse(next.seal_costs[state.broken_seals].serialize())
	if quote.seal == next.seal_costs.size():
		for definition in _config.sigils:
			if definition.id == id:
				break
			quote.stones[definition.id] = BigDecimal.parse(next.unlock_stones_each_prior.serialize())
	quote.can_apply = quote.has_funds(state)
	return quote


func apply_unlock(id: String, expected_seal: int) -> bool:
	var quote := quote_unlock(id)
	if quote == null or quote.seal != expected_seal or not _commit(quote):
		return false
	if quote.seal == _config.find_sigil(id).seal_costs.size():
		state.sigils[id].level = 1
		state.broken_seals = 0
	else:
		state.broken_seals = quote.seal
	return true


## The first earned milestone wins in config order. Otherwise keep the displayed
## target until claimed, choosing the largest fraction only on first selection.
func quote_claim() -> LinhAnQuote:
	var selected := _select_target()
	_visible_target = selected.sigil_id if selected != null else ""
	return selected


func _select_target() -> LinhAnQuote:
	if not state.is_valid(_config):
		return null
	var best: LinhAnQuote
	var visible: LinhAnQuote
	for definition in _config.sigils:
		var row := state.sigils[definition.id]
		if row.level == 0:
			break
		if row.claimed == _config.milestones.size():
			continue
		var candidate := _milestone_quote(row, _config.milestones[row.claimed])
		if candidate.can_apply:
			return candidate
		if row.id == _visible_target:
			visible = candidate
		if best == null or candidate.further_than(best):
			best = candidate
	return visible if visible != null else best


func _milestone_quote(row: LinhAnState.Sigil, milestone: LinhAnConfig.Milestone) -> LinhAnQuote:
	var quote := LinhAnQuote.new()
	quote.sigil_id = row.id
	quote.milestone = row.claimed + 1
	quote.reward = BigDecimal.parse(milestone.reward.serialize())
	quote.can_apply = milestone.reached(row.level, row.ascensions)
	if not milestone.requires_ascension:
		quote.goal = BigDecimal.parse(str(milestone.target))
		quote.progress = BigDecimal.parse(str(row.level))
	elif quote.can_apply:
		quote.progress = BigDecimal.parse("1")
		quote.goal = quote.progress
	else:
		# After milestone 3 and before first ascension the row must be at cap.
		# Having both resources is 100% progress, not an earned ascension.
		var cost := _prices[row.id].ascension(row.level)
		var stones := row.ascension_stones()
		var paid := state.essence if state.essence.compare(cost) < 0 else cost
		if row.stones.multiply(cost).compare(paid.multiply(stones)) < 0:
			quote.goal = stones
			quote.progress = BigDecimal.parse(row.stones.serialize())
		else:
			quote.goal = BigDecimal.parse(cost.serialize())
			quote.progress = BigDecimal.parse(paid.serialize())
	return quote


func apply_claim(id: String, expected_milestone: int) -> bool:
	var quote := _select_target()
	if not can(quote) or quote.sigil_id != id or quote.milestone != expected_milestone:
		return false
	var row := state.sigils[id]
	row.stones = row.stones.add(quote.reward)
	row.claimed = quote.milestone
	_visible_target = ""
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


func can_focus(id: String) -> bool:
	return id != state.focused_id and _is_open(id)


func set_focus(id: String) -> bool:
	if not can_focus(id):
		return false
	state.focused_id = id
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
	copy._visible_target = _visible_target
	return copy


func prewarm_prices() -> void:
	for id in state.sigils:
		var row := state.sigils[id]
		if row.level > 0:
			_prices[id].cost(1, mini(row.cap(), LinhAnPrices.LAST_LEVEL - 1))
