class_name ConfigSchema
extends RefCounted

const OBJECTS := {
	"progression/phantoms": {"cooldown_ticks": "positive_count", "phantoms": "array"},
	"progression/dark_hall": {"shop_gate": "positive_count", "dark_upgrades": "array"},
	"generators/purification": {"price_growth_tenths": "positive_count",
		"output_per_second": "positive_big", "amplification_factor": "positive", "tiers": "array"},
	"progression/breakthrough": {"threshold": "positive_big", "threshold_growth": "positive_big",
		"matter_base": "positive_count", "matter_per_stage": "count", "convergence_count": "positive_count",
		"income_growth": "growth", "passive_factor": "positive", "seal_gift": "positive_count", "array_nodes": "array"},
	"talents/talents": {"unlock_ts": "positive_count", "initial_points": "positive_count",
		"points_interval": "positive_count", "points_per_breakthrough": "count", "max_points": "positive_count", "talents": "array"},
	"thuc_tinh/refinement": {"ts": "positive_count", "gain_per_rank": "positive", "prices": "array"},
	"progression/cycle_rebirth": {"reward_step": "positive_big", "second_factor": "positive",
		"third_factor": "positive", "gates": "array"},
	"config/game_config": {"tick_seconds": "positive", "autosave_seconds": "positive"},
	"config/offline": {"cap_seconds": "count", "automation": "disabled"},
	"config/economy": {"cost_growth": "growth", "speed_per_level": "nonnegative",
		"power_growth": "positive_big", "base_multiplier": "positive", "base_exponent": "positive"},
	"progression/ascension": {"max_level": "positive_count", "ascension_level_bonus": "count",
		"base_max_rank": "positive_count", "rank_interval": "positive_count", "rank_limit": "positive_count",
		"ascension_gain_factor": "positive_big", "ascension_cost_factor": "positive_big"},
	"progression/rebirth": {"threshold": "positive_big", "reward_exponent": "positive"},
	"resonance/resonance": {"max_links": "positive_count", "pairs": "array"},
}
const COLLECTIONS := {
	"progression/phantoms": "phantoms",
	"progression/dark_hall": "dark_upgrades",
	"generators/purification": "tiers",
	"progression/breakthrough": "array_nodes",
	"talents/talents": "talents",
	"thuc_tinh/thuc_tinh": "permissions", "thuc_tinh/formations": "forms",
	"progression/cycle_rebirth": "gates",
	"runes/runes": "runes", "upgrades/upgrades": "upgrades",
	"resonance/resonance": "pairs", "mastery/mastery": "milestones",
}
const RECORDS := {
	"phantoms": {"id": "id", "gate": "positive_count", "cost": "positive_big"},
	"dark_upgrades": {"id": "id", "gate": "positive_count", "step": "positive_count", "prices": "array"},
	"tiers": {"id": "id", "base_cost": "positive_count"},
	"array_nodes": {"id": "id", "stage": "positive_count", "factor": "positive"},
	"talents": {"id": "id", "branch": "id", "prerequisite": "id", "value": "positive", "condition": "count"},
	"permissions": {"id": "id", "ts": "positive_count", "price": "count"},
	"forms": {"id": "id", "ts": "positive_count", "price": "count", "effect": "id",
		"bonus": "positive", "slots": "array"},
	"gates": {"id": "id", "threshold": "positive_big", "all_ascended": "count",
		"subset_ascended": "count", "subset_size": "count", "requires": "id",
		"reward": "positive_count"},
	"runes": {"id": "id", "name": "label", "unlock_cost": "big",
		"base_upgrade_cost": "big", "base_period": "positive",
		"base_power": "positive_big", "visual_id": "id"},
	"upgrades": {"id": "id", "base_cost": "big", "cost_growth": "growth",
		"effect_type": "upgrade_effect", "effect_per_level": "nonnegative", "max_level": "optional_cap"},
	"pairs": {"id": "id", "rune_ids": "pair", "effect_type": "pair_effect", "value": "positive"},
	"milestones": {"id": "id", "threshold": "positive_big", "bonus": "positive"},
}
const UPGRADE_EFFECTS := ["multiplier", "exponent", "speed", "ascension_gain"]
const PAIR_EFFECTS := ["power_gain_multiplier", "speed_multiplier", "soul_reward_multiplier",
	"exponent_bonus", "upgrade_cost_multiplier"]
const MAX_SAFE_COUNT := 9007199254740991

var _id_pattern := RegEx.create_from_string("^[a-z][a-z0-9]*(?:_[a-z0-9]+)*\\z")


func decode(input: Dictionary, schema: Dictionary, where: String, errors: PackedStringArray) -> Dictionary:
	var output := {}
	for key: Variant in input:
		if not schema.has(key):
			errors.append("%s.%s: unknown field" % [where, key])
	for key: String in schema:
		var kind: String = schema[key]
		if not input.has(key) or not _valid(input.get(key), kind):
			errors.append("%s.%s: expected %s" % [where, key, kind])
			continue
		output[key] = _convert(input[key], kind)
	return output


func _valid(value: Variant, kind: String) -> bool:
	match kind:
		"id": return value is String and _id_pattern.search(value) != null
		"label": return value is String and not value.strip_edges().is_empty()
		"array": return value is Array
		"pair":
			return value is Array and value.size() == 2 and _valid(value[0], "id") \
				and _valid(value[1], "id") and value[0] != value[1]
		"upgrade_effect": return value in UPGRADE_EFFECTS
		"pair_effect": return value in PAIR_EFFECTS
		"disabled": return value is bool and not value
		"big", "positive_big":
			var number := BigNumber.parse(value) if value is String else null
			return number != null and (kind == "big" or number.compare(BigNumber.new()) > 0)
		"optional_cap":
			return value == null or _valid(value, "positive_count")
	if not (value is float or value is int) or not is_finite(float(value)):
		return false
	match kind:
		"count", "positive_count":
			return value >= (1 if kind == "positive_count" else 0) \
				and value <= MAX_SAFE_COUNT and value == floorf(value)
		"growth": return value > 1
		"nonnegative": return value >= 0
		"positive": return value > 0
	return false


func _convert(value: Variant, kind: String) -> Variant:
	match kind:
		"big", "positive_big": return BigNumber.parse(value)
		"count", "positive_count": return int(value)
		"optional_cap": return int(value) if value != null else null
		"growth", "nonnegative", "positive": return float(value)
	return value
