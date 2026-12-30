class_name ResonanceHandler
extends RefCounted

var _pairs: Dictionary[String, ResonancePairConfig] = {}
var _capacity: int
var awakening: AwakeningConfig


class Effects:
	var speed_by_rune: Dictionary[String, float] = {}
	var gain_by_rune: Dictionary[String, float] = {}
	var soul_reward := 1.0
	var exponent := 0.0
	var upgrade_cost := 1.0
	var active: Array[String] = []
	var form := ""
	var form_speed := 1.0
	var form_reward := 1.0
	var income := 1.0

	func speed(id: String, soul: float) -> float:
		return soul * speed_by_rune.get(id, 1.0) * form_speed

	func gain(id: String, soul: float, refinement: float) -> float:
		return soul * gain_by_rune.get(id, 1.0) * refinement


func _init(pairs: Array[ResonancePairConfig], capacity: int, config: AwakeningConfig = null) -> void:
	awakening = config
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


func validate_change(links: Array[String], current: Array[String],
		unlocked: Dictionary[String, bool], rebirth_count: int,
		build: AwakeningState = null) -> ProgressionResult.Code:
	if awakening != null:
		if build == null:
			return ProgressionResult.Code.LOCKED
		rebirth_count = build.ts
	var status := validate(links, rebirth_count)
	if status != ProgressionResult.Code.OK:
		return status
	for id: String in links:
		if not current.has(id) and (not _is_ready(_pairs[id], unlocked) \
				or (awakening != null and not build.can_link(awakening, id))):
			return ProgressionResult.Code.LOCKED
	return ProgressionResult.Code.OK


func _is_ready(pair: ResonancePairConfig, unlocked: Dictionary[String, bool]) -> bool:
	return unlocked.has(pair.rune_ids[0]) and unlocked.has(pair.rune_ids[1])


func effects(links: Array[String], unlocked: Dictionary[String, bool], rebirth_count: int,
		build: AwakeningState = null) -> Effects:
	var result := Effects.new()
	if awakening != null:
		if build == null:
			return result
		rebirth_count = build.ts
		result.form = build.active_form(awakening, unlocked.size())
		if not result.form.is_empty():
			var form := awakening.forms[result.form]
			match form.effect:
				"income": result.income += form.bonus
				"speed": result.form_speed += form.bonus
				"reward": result.form_reward += form.bonus
	if links.is_empty() or validate(links, rebirth_count) != ProgressionResult.Code.OK:
		return result
	for id: String in links:
		var pair := _pairs[id]
		var ids := pair.rune_ids
		if not _is_ready(pair, unlocked) or (awakening != null and not build.can_link(awakening, id)):
			continue
		result.active.append(id)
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


func pair_states(links: Array[String], unlocked: Dictionary[String, bool], build: AwakeningState = null) -> Dictionary:
	var states := {}
	for id: String in _pairs:
		var allowed := awakening == null or (build != null and build.can_link(awakening, id))
		var owned := awakening == null or (build != null and build.owns_pair(awakening, id))
		var ready := allowed and _is_ready(_pairs[id], unlocked)
		var linked := links.has(id)
		var replace := "" if linked or not ready else _gated_preference(links, build)
		var proposed := links.duplicate()
		if not replace.is_empty():
			proposed.erase(replace)
		proposed.append(id)
		states[id] = {
			"linked": linked, "ready": ready, "allowed": allowed, "owned": owned,
			"replace": replace, "available": linked or (allowed and validate(proposed, 1) == ProgressionResult.Code.OK),
		}
	return states


# A gated preference from a migrated or reset build may release its slot only
# when the player explicitly connects a valid replacement. Keep its permission.
func _gated_preference(links: Array[String], build: AwakeningState) -> String:
	if awakening == null or build == null or links.size() < _capacity:
		return ""
	for index: int in range(links.size() - 1, -1, -1):
		var id := links[index]
		if not build.can_link(awakening, id):
			return id
	return ""
