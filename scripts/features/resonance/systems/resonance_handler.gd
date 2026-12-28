class_name ResonanceHandler
extends RefCounted

var _pairs: Dictionary[String, ResonancePairConfig] = {}
var _capacity: int


class Effects:
	var speed_by_rune: Dictionary[String, float] = {}
	var gain_by_rune: Dictionary[String, float] = {}
	var soul_reward := 1.0
	var exponent := 0.0
	var upgrade_cost := 1.0


func _init(pairs: Array[ResonancePairConfig], capacity: int) -> void:
	for pair: ResonancePairConfig in pairs:
		_pairs[pair.id] = pair
	_capacity = capacity


func validate(links: Array[String], rebirth_count: int) -> ProgressionResult.Code:
	if rebirth_count <= 0:
		return ProgressionResult.Code.LOCKED
	if links.size() > _capacity:
		return ProgressionResult.Code.RESONANCE_CAPACITY
	var used: Dictionary[String, bool] = {}
	for id: String in links:
		var pair: ResonancePairConfig = _pairs.get(id)
		if pair == null:
			return ProgressionResult.Code.UNKNOWN_PAIR
		for rune_id: String in pair.rune_ids:
			if used.has(rune_id):
				return ProgressionResult.Code.RESONANCE_OVERLAP
			used[rune_id] = true
	return ProgressionResult.Code.OK


func effects(links: Array[String], unlocked: Dictionary[String, bool], rebirth_count: int) -> Effects:
	var result := Effects.new()
	if links.is_empty() or validate(links, rebirth_count) != ProgressionResult.Code.OK:
		return result
	for id: String in links:
		var pair := _pairs[id]
		var ids := pair.rune_ids
		if not unlocked.has(ids[0]) or not unlocked.has(ids[1]):
			continue
		match pair.effect_type:
			"speed_multiplier":
				for rune_id: String in ids:
					result.speed_by_rune[rune_id] = pair.value
			"power_gain_multiplier":
				for rune_id: String in ids:
					result.gain_by_rune[rune_id] = pair.value
			"soul_reward_multiplier":
				result.soul_reward *= pair.value
			"exponent_bonus":
				result.exponent += pair.value
			"upgrade_cost_multiplier":
				result.upgrade_cost *= pair.value
	return result


func pair_states(links: Array[String], unlocked: Dictionary[String, bool]) -> Dictionary:
	var states := {}
	for id: String in _pairs:
		var ids := _pairs[id].rune_ids
		var linked := links.has(id)
		var proposed := links.duplicate()
		proposed.append(id)
		states[id] = {
			"linked": linked, "ready": unlocked.has(ids[0]) and unlocked.has(ids[1]),
			"available": linked or validate(proposed, 1) == ProgressionResult.Code.OK,
		}
	return states
