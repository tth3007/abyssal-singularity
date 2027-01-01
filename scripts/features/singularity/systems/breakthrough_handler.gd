class_name BreakthroughHandler
extends RefCounted

const CODE := ProgressionResult.Code
const LIMIT := int(BigNumber.EXACT_FLOAT_LIMIT) - 1
# Fifteen fractional digits, independent of wallet magnitude and below 2^53.
const FRACTION_SCALE := 1_000_000_000_000_000
var required_ts: int
var convergence_count: int
# Indexed by completed Breakthroughs. Every entry is an exact power of ten.
var _thresholds: Array[BigNumber] = []
var _matter_base: int
var _matter_per_stage: int
var _nodes: Dictionary
var _income_growth: float
var _gate_growth: BigNumber
var _passive_factor: float
var _gift: int


func _init(settings: Dictionary, nodes: Dictionary, transcendence_ts: int) -> void:
	_nodes = nodes
	_income_growth = settings.income_growth
	_gate_growth = settings.threshold_growth
	_passive_factor = settings.passive_factor
	_gift = settings.seal_gift
	required_ts = transcendence_ts
	convergence_count = settings.convergence_count
	_matter_base = settings.matter_base
	_matter_per_stage = settings.matter_per_stage
	for stage: int in convergence_count:
		_thresholds.append(settings.threshold.mul(settings.threshold_growth.pow(float(stage))))


# A converged build keeps showing the last gate that it passed.
func threshold(count: int) -> BigNumber:
	return _thresholds[clampi(count, 0, _thresholds.size() - 1)]


func matter_factor(count: int) -> int:
	return _matter_base + _matter_per_stage * clampi(count, 0, convergence_count)


static func _offset(gate: BigNumber) -> int:
	return gate.decimal_exponent() - 1


# The monotonically increasing count is the permanent claim ledger.
func unlocked(count: int, id: String) -> bool:
	return count >= _nodes[id].stage


func factor(count: int, id: String) -> float:
	return _nodes[id].factor if unlocked(count, id) else 1.0


func income_factor(count: int) -> float:
	return factor(count, "income") * pow(_income_growth, clampi(count, 0, convergence_count))


# Values that depend only on the count. The last stage has no further gate or Matter.
func stage_values(count: int) -> Dictionary:
	var open := count < convergence_count
	return {"income_factor": income_factor(count), "matter_factor": matter_factor(count) if open else 0,
		"threshold": threshold(count).serialize() if open else {}}


func milestones(count: int) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var pending := true
	for id: String in _nodes:
		var reached := unlocked(count, id)
		var row: Dictionary = _nodes[id].duplicate()
		row["status"] = "reached" if reached else ("next" if pending else "locked")
		rows.append(row)
		if not reached:
			pending = false
	return rows


# Passive Matter measures Essence from the unscaled base gate.
func passive_rate(count: int, essence: BigNumber, bonus_factor := 1.0) -> float:
	if count != convergence_count or essence.compare(_thresholds[0]) < 0:
		return 0.0
	var input := essence.log10() - _offset(_thresholds[0])
	return _passive_factor * sqrt(input) * bonus_factor if is_finite(input) and input >= 1.0 else 0.0


class Credit:
	var amount: int
	var remainder: float


func passive_credit(count: int, essence: BigNumber, seconds: float, balance: int, remainder: float, bonus_factor := 1.0) -> Credit:
	var delta := passive_rate(count, essence, bonus_factor) * seconds
	if not is_finite(delta) or delta < 0 or delta >= BigNumber.EXACT_FLOAT_LIMIT \
			or not is_finite(remainder) or remainder < 0 or remainder >= 1 or balance < 0 or balance > LIMIT:
		return null
	var credit := Credit.new()
	credit.amount = balance
	credit.remainder = remainder
	if balance == LIMIT or delta == 0:
		return credit
	# Split before scaling. Repeated decimal ticks (e.g. ten times 0.1)
	# must cross an integer on the correct tick, including across reloads.
	var whole := floori(delta)
	var units := mini(roundi(remainder * FRACTION_SCALE), FRACTION_SCALE - 1)
	units += roundi((delta - whole) * FRACTION_SCALE)
	if units >= FRACTION_SCALE:
		whole += 1
		units -= FRACTION_SCALE
	credit.amount += mini(whole, LIMIT - balance)
	credit.remainder = float(units) / FRACTION_SCALE
	return credit


func preview(ts: int, essence: BigNumber, count: int, balance: int, revision: int,
		seals: int = 0, reward_bonus := 0) -> BreakthroughQuote:
	var quote := BreakthroughQuote.new(CODE.LOCKED)
	quote.ts = ts
	quote.required_ts = required_ts
	quote.count = count
	quote.balance = balance
	quote.revision = revision
	var gate := threshold(count)
	quote.threshold = gate.serialize()
	quote.final_stage = convergence_count
	quote.converged = count >= convergence_count
	quote.is_final = count == convergence_count - 1
	quote.seals = seals
	quote.gate_growth = _gate_growth.serialize()
	quote.income_growth = _income_growth
	quote.now = stage_values(count)
	if not quote.converged:
		quote.after = stage_values(count + 1)
	var enough := essence.compare(gate) >= 0
	if enough:
		quote.fraction = 1.0
	elif essence.compare(BigNumber.new()) > 0:
		quote.fraction = minf(0.999, pow(10.0, essence.log10() - gate.log10()))
	if quote.converged or ts < required_ts:
		return quote
	if not enough:
		quote.error_code = CODE.BELOW_THRESHOLD
		return quote
	var reward := _reward(essence, gate) * matter_factor(count)
	if reward_bonus < 0 or reward < 1 or reward > LIMIT - reward_bonus:
		quote.error_code = CODE.NUMERIC_LIMIT
		return quote
	reward += reward_bonus
	if count < 0 or balance < 0 or revision < 0 or revision >= LIMIT or reward < 1 or balance > LIMIT - reward:
		quote.error_code = CODE.NUMERIC_LIMIT
		return quote
	if quote.is_final:
		if seals < 0 or seals > LIMIT - _gift:
			quote.error_code = CODE.NUMERIC_LIMIT
			return quote
		quote.seal_gift = _gift
	quote.reward = reward
	quote.error_code = CODE.OK
	return quote


func _reward(essence: BigNumber, gate: BigNumber) -> int:
	var offset := _offset(gate)
	var input := essence.log10() - offset
	if not is_finite(input) or input < 1.0:
		return 0
	var estimate := floori(sqrt(input))
	# log10 can round up just below a perfect square. Its integer part is
	# exactly the decimal exponent. Certify adjacent bands without squaring
	# a candidate that could overflow int64 at MAX_EXP.
	var whole := essence.decimal_exponent() - offset
	@warning_ignore("integer_division")
	if estimate > whole / estimate:
		return estimate - 1
	@warning_ignore("integer_division")
	if estimate + 1 <= whole / (estimate + 1):
		return estimate + 1
	return estimate
