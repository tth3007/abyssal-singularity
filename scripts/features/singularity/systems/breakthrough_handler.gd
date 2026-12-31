class_name BreakthroughHandler
extends RefCounted

const CODE := ProgressionResult.Code
const LIMIT := int(BigNumber.EXACT_FLOAT_LIMIT) - 1
var required_ts: int
var convergence_count: int
var _threshold: BigNumber
var _offset: int


func _init(settings: Dictionary, transcendence_ts: int) -> void:
	required_ts = transcendence_ts
	convergence_count = settings.convergence_count
	_threshold = settings.threshold
	_offset = _threshold.decimal_exponent() - 1


func preview(ts: int, essence: BigNumber, count: int, balance: int, revision: int) -> BreakthroughQuote:
	var quote := BreakthroughQuote.new(CODE.LOCKED)
	quote.ts = ts
	quote.required_ts = required_ts
	quote.count = count
	quote.balance = balance
	quote.revision = revision
	quote.threshold = _threshold.serialize()
	# The final transaction preserves the build and belongs to Convergence.
	quote.at_boundary = count >= convergence_count - 1
	var enough := essence.compare(_threshold) >= 0
	if enough:
		quote.fraction = 1.0
	elif essence.compare(BigNumber.new()) > 0:
		quote.fraction = minf(0.999, pow(10.0, essence.log10() - _threshold.log10()))
	if quote.at_boundary or ts < required_ts:
		return quote
	if not enough:
		quote.error_code = CODE.BELOW_THRESHOLD
		return quote
	var reward := _reward(essence)
	if count < 0 or balance < 0 or revision < 0 or revision >= LIMIT or reward < 1 or balance > LIMIT - reward:
		quote.error_code = CODE.NUMERIC_LIMIT
		return quote
	quote.reward = reward
	quote.error_code = CODE.OK
	return quote


func _reward(essence: BigNumber) -> int:
	var input := essence.log10() - _offset
	if not is_finite(input) or input < 1.0:
		return 0
	var estimate := floori(sqrt(input))
	# log10 can round up just below a perfect square. Its integer part is
	# exactly the decimal exponent. Certify adjacent bands without squaring
	# a candidate that could overflow int64 at MAX_EXP.
	var whole := essence.decimal_exponent() - _offset
	@warning_ignore("integer_division")
	if estimate > whole / estimate:
		return estimate - 1
	@warning_ignore("integer_division")
	if estimate + 1 <= whole / (estimate + 1):
		return estimate + 1
	return estimate
