class_name PhantomSystem
extends RefCounted

const IDS := ["rune", "ascension", "rebirth", "soul_shop", "talent"]
const ORDER := ["soul_shop", "talent", "rune", "ascension", "rebirth"]
const CODE := ProgressionResult.Code
var _items: Dictionary
var cooldown_ticks: int


func _init(ticks: int, items: Dictionary) -> void:
	cooldown_ticks = ticks
	_items = items.duplicate(true)


static func valid_config(ticks: int, step: float, items: Dictionary, milestones: Dictionary) -> bool:
	if ticks <= 0 or not is_equal_approx(ticks * step, 1.0) or items.keys() != IDS \
			or not milestones.has_all(["echo_core", "echo_shop", "echo_talent"]):
		return false
	for id: String in IDS:
		var gate: int = milestones.echo_core.stage if id in IDS.slice(0, 3) else \
			(milestones.echo_shop.stage if id == "soul_shop" else milestones.echo_talent.stage)
		if items[id].gate != gate:
			return false
	return true


func gate(id: String) -> int:
	return _items[id].gate


func available(count: int) -> bool:
	return count >= gate("rune")


func quote(state: PhantomState, count: int, energy: BigNumber, revision: int, id: String) -> PhantomQuote:
	var result := PhantomQuote.new(CODE.INVALID_TARGET)
	result.id = id
	result.revision = revision
	result.before = energy
	if not _items.has(id):
		return result
	result.cost = _items[id].cost
	if count < gate(id):
		result.error_code = CODE.LOCKED
	elif id in state.owned:
		result.error_code = CODE.ALREADY_OWNED
	elif revision < 0 or revision >= int(BigNumber.EXACT_FLOAT_LIMIT) - 1:
		result.error_code = CODE.NUMERIC_LIMIT
	elif energy.compare(result.cost) < 0:
		result.error_code = CODE.INSUFFICIENT_ENERGY
	else:
		result.after = energy.sub(result.cost)
		if result.after == null or result.after.compare(energy) >= 0:
			result.error_code = CODE.NUMERIC_LIMIT
		else:
			result.error_code = CODE.OK
	return result


func view(state: PhantomState, count: int) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for id: String in IDS:
		rows.append({"id": id, "gate": gate(id), "unlocked": count >= gate(id),
			"owned": id in state.owned, "enabled": id in state.enabled,
			"cost": _items[id].cost.serialize(), "cooldown": state.cooldowns.get(id, 0)})
	return rows


func restore(raw: Variant, count: int) -> PhantomState:
	var fields := ["owned", "enabled", "cooldowns", "minimum_reward", "shop_priority",
		"talent_priority", "warning", "pending_rebirth"]
	if not raw is Dictionary or raw.size() != fields.size() or not raw.has_all(fields):
		return null
	if not raw.owned is Array or not raw.enabled is Array or not raw.cooldowns is Dictionary \
			or not raw.warning is bool or not raw.pending_rebirth is bool \
			or raw.shop_priority not in PhantomState.SHOP_PRIORITIES or raw.talent_priority not in PhantomState.TALENT_PRIORITIES:
		return null
	var result := PhantomState.new()
	for id: Variant in raw.owned:
		if not id is String or id not in IDS or id in result.owned or count < gate(id):
			return null
		result.owned.append(id)
	for id: Variant in raw.enabled:
		if id not in result.owned or id in result.enabled:
			return null
		result.enabled.append(id)
	for id: Variant in raw.cooldowns:
		var ticks: Variant = raw.cooldowns[id]
		if id not in result.owned or not (ticks is int or ticks is float) or not is_finite(ticks) \
				or ticks != floorf(ticks) or ticks < 1 or ticks > cooldown_ticks:
			return null
		result.cooldowns[id] = int(ticks)
	if not raw.minimum_reward is Dictionary or raw.minimum_reward.size() != 2 or not raw.minimum_reward.has_all(["m", "e"]):
		return null
	result.minimum_reward = BigNumber.deserialize(raw.minimum_reward)
	if result.minimum_reward == null or result.minimum_reward.compare(BigNumber.new()) < 0 \
			or result.minimum_reward.compare(result.minimum_reward.floor_approx()) != 0 \
			or ("rebirth" in result.enabled and result.minimum_reward.compare(BigNumber.new()) <= 0) \
			or (raw.pending_rebirth and "rebirth" not in result.enabled):
		return null
	result.shop_priority = raw.shop_priority
	result.talent_priority = raw.talent_priority
	result.warning = raw.warning
	result.pending_rebirth = raw.pending_rebirth
	return result
