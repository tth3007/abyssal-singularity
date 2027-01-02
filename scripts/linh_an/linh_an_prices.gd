class_name LinhAnPrices
extends RefCounted

const LAST_LEVEL := LinhAnState.FIRST_CAP + LinhAnState.CAP_STEP * LinhAnState.MAX_ASCENSIONS

## Per definition. prefix[k] is the sum of P(1)..P(k), never the rounded sum.
var _prefix: Array[BigDecimal] = [BigDecimal.new()]
var _ascensions: Dictionary[int, BigDecimal] = {}
var _raw: BigDecimal
var _factor := BigDecimal.parse("1.1")
var _one := BigDecimal.parse("1")
var _ten := BigDecimal.parse("10")


func _init(definition: SigilDefinition) -> void:
	_raw = definition.base_upgrade_cost


## Called only with validated levels. The last price is P(299).
func _ensure(last: int) -> void:
	for level in range(_prefix.size(), last + 1):
		if level > 1:
			_raw = _raw.multiply(_factor)
		_prefix.append(_prefix.back().add(_raw.divide_ceil(_one)))
		if level >= LinhAnState.FIRST_CAP and level % LinhAnState.CAP_STEP == 0:
			_ascensions[level] = _raw.multiply(_ten).divide_ceil(_one)


func ascension(cap: int) -> BigDecimal:
	if cap < LinhAnState.FIRST_CAP or cap >= LAST_LEVEL or cap % LinhAnState.CAP_STEP != 0:
		return null
	_ensure(cap)
	return _ascensions[cap]


func cost(level: int, count: int) -> BigDecimal:
	if level < 1 or count < 1 or count > LAST_LEVEL - level:
		return null
	_ensure(level + count - 1)
	return _prefix[level + count - 1].subtract(_prefix[level - 1])


func affordable(level: int, cap: int, budget: BigDecimal) -> int:
	if level < 1 or cap <= level or cap > LAST_LEVEL or budget == null:
		return 0
	_ensure(cap - 1)
	var limit := budget.add(_prefix[level - 1])
	var low := level
	var high := cap
	while low < high:
		@warning_ignore("integer_division")
		var mid := (low + high + 1) / 2
		if _prefix[mid - 1].compare(limit) <= 0:
			low = mid
		else:
			high = mid - 1
	return low - level
