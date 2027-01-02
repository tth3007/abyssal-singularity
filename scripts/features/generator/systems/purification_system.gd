class_name PurificationSystem
extends RefCounted

const CODE := ProgressionResult.Code
const TIERS := PurificationState.TIERS
const WALLET_LIMIT := int(BigNumber.EXACT_FLOAT_LIMIT) - 1
const DECIMAL_BASE := 10

var _prices: Dictionary[String, Array] = {}
var _rates: Array[BigNumber] = []
var _amplification_factor: float
var _one := BigNumber.parse("1")
var _zero := BigNumber.new()


func _init(tiers: Dictionary, growth_tenths: int, amplification_factor: float) -> void:
	_amplification_factor = amplification_factor
	for id: String in TIERS:
		_rates.append(tiers[id].output_per_second)
		var by_discount: Array[PackedInt64Array] = []
		for discount: int in range(4):
			by_discount.append(_price_table(tiers[id].base_cost, growth_tenths, discount))
		_prices[id] = by_discount


func preview(state: PurificationState, unlocked: bool, id: String, balance: int, revision: int, discount_tenths := 0) -> PurificationQuote:
	var quote := PurificationQuote.new(CODE.INVALID_TARGET)
	quote.tier_id = id
	quote.balance = balance
	quote.revision = revision
	if not _prices.has(id):
		return quote
	var index := TIERS.find(id)
	quote.bought = state.bought[index]
	if discount_tenths not in range(4):
		quote.error_code = CODE.NUMERIC_LIMIT
		return quote
	var prices: PackedInt64Array = _prices[id][discount_tenths]
	if quote.bought >= 0 and quote.bought < prices.size():
		quote.cost = prices[quote.bought]
	if not unlocked:
		quote.error_code = CODE.LOCKED
	elif quote.cost == 0 or balance < 0 or balance > WALLET_LIMIT or revision < 0 or revision >= WALLET_LIMIT:
		quote.error_code = CODE.NUMERIC_LIMIT
	elif balance < quote.cost:
		quote.error_code = CODE.INSUFFICIENT_MATTER
	else:
		quote.error_code = CODE.OK
	return quote


func after_purchase(state: PurificationState, id: String) -> PurificationState:
	var index := TIERS.find(id)
	var owned := _add(state.owned[index], _one)
	if owned == null or owned.compare(state.owned[index]) <= 0:
		return null
	var next := state.copy()
	next.owned[index] = owned
	next.bought[index] += 1
	return next


func after_tick(state: PurificationState, seconds: float, energy_factor := 1.0) -> PurificationState:
	var elapsed := BigNumber.from_factor(seconds)
	var next := state.copy()
	for index: int in TIERS.size():
		var producer := state.owned[index]
		if producer.compare(_zero) == 0:
			continue
		var target := index + 1
		var before := state.energy if target == TIERS.size() else state.owned[target]
		var rate := _output_per_second(producer, index, energy_factor)
		if rate == null:
			return null
		var after := _add(before, rate.mul(elapsed))
		if after == null:
			return null
		if target == TIERS.size():
			next.energy = after
		else:
			next.owned[target] = after
	return next


func amplification(energy: BigNumber) -> float:
	if energy.compare(_zero) == 0:
		return 1.0
	return 1.0 + _amplification_factor * _one.add(energy).log10()


func view(state: PurificationState, unlocked: bool, energy_factor := 1.0) -> Dictionary:
	var result := state.snapshot()
	result["unlocked"] = unlocked
	result["amplification"] = amplification(state.energy)
	for index: int in TIERS.size():
		var output := _output_per_second(state.owned[index], index, energy_factor)
		result.tiers[TIERS[index]]["output_per_second"] = output.serialize() if output != null else {}
	return result


func _output_per_second(owned: BigNumber, index: int, energy_factor: float) -> BigNumber:
	var output := owned.mul(_rates[index])
	if index == TIERS.size() - 1 and energy_factor != 1.0 and output != null:
		return output.mul(BigNumber.from_factor(energy_factor))
	return output


func _add(balance: BigNumber, delta: BigNumber) -> BigNumber:
	if delta == null:
		return null
	var total := balance.add(delta)
	# Commit at save precision so a reload cannot change the next chain step.
	return BigNumber.deserialize(total.serialize()) if total != null else null


func _price_table(base_cost: int, growth_tenths: int, discount_tenths: int) -> PackedInt64Array:
	var prices := PackedInt64Array()
	var digits := str(base_cost)
	var decimals := 0
	while true:
		var discounted := _multiply_digits(digits, 10 - discount_tenths)
		var split := maxi(0, discounted.length() - decimals - 1)
		var whole := discounted.left(split)
		if whole.length() > str(WALLET_LIMIT).length():
			break
		var fraction := discounted.substr(split)
		var cost := whole.to_int() + int(not fraction.lstrip("0").is_empty())
		if cost > WALLET_LIMIT:
			break
		prices.append(cost)
		digits = _multiply_digits(digits, growth_tenths)
		decimals += 1
	return prices


# Track c * growth_tenths^n as decimal digits; move the point n places
# before rounding once. No float cancellation at the wallet boundary.
func _multiply_digits(digits: String, factor: int) -> String:
	var carry := 0
	var product := ""
	for index: int in range(digits.length() - 1, -1, -1):
		var digit := (digits.unicode_at(index) - 48) * factor + carry
		product = str(digit % DECIMAL_BASE) + product
		@warning_ignore("integer_division")
		carry = digit / DECIMAL_BASE
	return (str(carry) if carry > 0 else "") + product
