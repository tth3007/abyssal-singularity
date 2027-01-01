class_name CycleRebirth
extends RefCounted

const CODE := ProgressionResult.Code
# Fractional factors can land a hair under a whole Soul Stone.
const ROUNDING_GUARD := 1e-9
var _gates: CycleGates


class Inputs:
	var ts: int
	var breakthroughs: int
	var lifetime: int
	var revision: int
	var essence: BigNumber
	var balance: BigNumber
	var ascensions: Array[int] = []
	var rune_count: int
	var blood_rank: int
	var defaults_active: int
	var default_count: int
	var form_active: bool
	var pair_reward: float
	var talent_reward := 1.0
	var array_reward := 1.0


func _init(gates: CycleGates) -> void:
	_gates = gates


func preview(source: Inputs) -> RebirthQuote:
	var gate := _gates.next(source.ts, source.breakthroughs)
	var quote := RebirthQuote.new(CODE.OK)
	quote.cycle = source.ts
	quote.revision = source.revision
	quote.base_reward = gate.reward
	for row: Array in [[1.0, gate.threshold], [gate.second_factor, gate.second], [gate.third_factor, gate.third]]:
		quote.bands.append({"factor": row[0], "essence": row[1].serialize(),
			"reached": source.essence.compare(row[1]) >= 0})
	_requirements(quote, gate, source)
	if not quote.ok:
		return quote
	if maxi(source.lifetime, source.revision) >= int(BigNumber.EXACT_FLOAT_LIMIT) - 1 or source.ts > source.lifetime \
			or not is_finite(source.essence.log10()):
		quote.error_code = CODE.NUMERIC_LIMIT
		return quote
	# Never use a rounded logarithm to choose the band.
	var band := 1.0
	if source.essence.compare(gate.third) >= 0:
		band = gate.third_factor
	elif source.essence.compare(gate.second) >= 0:
		band = gate.second_factor
	quote.band_factor = band
	var raw := gate.reward * band * source.pair_reward * source.talent_reward * source.array_reward
	if not is_finite(raw) or raw < 1 or raw >= BigNumber.EXACT_FLOAT_LIMIT:
		quote.error_code = CODE.NUMERIC_LIMIT
		return quote
	quote.reward = BigNumber.parse(str(floori(raw + ROUNDING_GUARD)))
	quote.balance_after = source.balance.add(quote.reward)
	if quote.balance_after == null or quote.balance_after.compare(source.balance) <= 0:
		quote.error_code = CODE.NUMERIC_LIMIT
		return quote
	return quote


func _requirements(quote: RebirthQuote, gate: CycleGates.Gate, source: Inputs) -> void:
	var enough := source.essence.compare(gate.threshold) >= 0
	quote.requirements.append({"kind": "essence", "current": source.essence.serialize(),
		"required": gate.threshold.serialize(), "met": enough})
	if not enough:
		quote.error_code = CODE.BELOW_THRESHOLD
	_check(quote, "open", source.ascensions.size(), source.rune_count)
	if gate.all_ascended > 0:
		_ascensions(quote, source, gate.all_ascended, source.rune_count)
	if gate.subset_size > 0:
		_ascensions(quote, source, gate.subset_ascended, gate.subset_size)
	match gate.requires:
		"blood":
			_check(quote, "blood", source.blood_rank, 1)
		"defaults":
			_check(quote, "defaults", source.defaults_active, source.default_count)
		"form":
			_check(quote, "form", int(source.form_active), 1)


func _ascensions(quote: RebirthQuote, source: Inputs, level: int, needed: int) -> void:
	var count := 0
	for ascension: int in source.ascensions:
		if ascension >= level:
			count += 1
	_check(quote, "ascension", count, needed, level)


func _check(quote: RebirthQuote, kind: String, current: int, required: int, level: int = 0) -> void:
	quote.requirements.append({"kind": kind, "level": level, "current": current,
		"required": required, "met": current >= required})
	if current < required and quote.ok:
		quote.error_code = CODE.LOCKED
