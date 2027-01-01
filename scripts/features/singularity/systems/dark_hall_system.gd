class_name DarkHallSystem
extends RefCounted
## Data-driven permanent upgrades; one exact integer currency and rank per commit.

const IDS := ["matter_reward", "purification_discount", "energy_yield", "convergence_yield"]
const CODE := ProgressionResult.Code
const LIMIT := int(BigNumber.EXACT_FLOAT_LIMIT) - 1
var shop_gate: int
var _items: Dictionary


func _init(gate: int, items: Dictionary) -> void:
	shop_gate = gate
	_items = items.duplicate(true)


static func valid_config(gate: int, items: Dictionary, final_stage: int) -> bool:
	if gate != 2 or items.keys() != IDS or final_stage <= gate:
		return false
	for id: String in IDS:
		var row: Dictionary = items[id]
		if row.gate != (final_stage if id == "convergence_yield" else gate) or row.step != 1 or row.prices.size() != 3:
			return false
		var previous := 0
		for price: Variant in row.prices:
			if not (price is int or price is float) or not is_finite(price) or price != floorf(price) \
					or price <= previous or price > LIMIT:
				return false
			previous = int(price)
	return true


func unlocked(count: int, id: String = "") -> bool:
	return count >= (shop_gate if id.is_empty() else int(_items[id].gate))


func valid_levels(levels: Variant, count: int) -> bool:
	if not levels is Dictionary:
		return false
	for id: Variant in levels:
		var level: Variant = levels[id]
		if not id is String or not _items.has(id) or not (level is int or level is float) \
				or not is_finite(level) or level != floorf(level) or level < 1 \
				or level > _items[id].prices.size() or not unlocked(count, id):
			return false
	return true


func preview(levels: Dictionary, count: int, id: String, balance: int, revision: int) -> DarkHallQuote:
	var quote := DarkHallQuote.new(CODE.INVALID_TARGET)
	quote.item_id = id
	quote.balance = balance
	quote.revision = revision
	if not _items.has(id):
		return quote
	quote.level = int(levels.get(id, 0))
	var prices: Array = _items[id].prices
	if quote.level < 0 or quote.level > prices.size() or balance < 0 or balance > LIMIT \
			or revision < 0 or revision >= LIMIT:
		quote.error_code = CODE.NUMERIC_LIMIT
	elif not unlocked(count, id):
		quote.error_code = CODE.LOCKED
	elif quote.level == prices.size():
		quote.error_code = CODE.LEVEL_CAP
	else:
		quote.cost = int(prices[quote.level])
		quote.error_code = CODE.OK if balance >= quote.cost else CODE.INSUFFICIENT_MATTER
	return quote


func _effect(levels: Dictionary, id: String) -> int:
	return int(levels.get(id, 0)) * int(_items[id].step)


func reward_bonus(levels: Dictionary) -> int:
	return _effect(levels, "matter_reward")


func discount_tenths(levels: Dictionary) -> int:
	return _effect(levels, "purification_discount")


func energy_factor(levels: Dictionary) -> float:
	return 1.0 + _effect(levels, "energy_yield") / 10.0


func passive_factor(levels: Dictionary) -> float:
	return 1.0 + _effect(levels, "convergence_yield") / 10.0


func view(levels: Dictionary, count: int) -> Dictionary:
	var rows: Array[Dictionary] = []
	for id: String in IDS:
		var row: Dictionary = _items[id]
		var level := int(levels.get(id, 0))
		rows.append({"id": id, "gate": row.gate, "level": level, "cap": row.prices.size(),
			"unlocked": unlocked(count, id), "before": level * row.step,
			"after": mini(level + 1, row.prices.size()) * row.step})
	return {"unlocked": unlocked(count), "gate": shop_gate, "rows": rows}
