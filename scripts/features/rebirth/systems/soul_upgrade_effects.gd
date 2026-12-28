class_name SoulUpgradeEffects
extends RefCounted

var _by_effect: Dictionary[String, UpgradeConfig] = {}


class Bonuses:
	var multiplier := 1.0
	var exponent := 0.0
	var speed := 1.0
	var ascension_gain := 1.0


func _init(upgrades: Array[UpgradeConfig]) -> void:
	for upgrade: UpgradeConfig in upgrades:
		_by_effect[upgrade.effect_type] = upgrade


func bonuses(levels: Dictionary[String, int]) -> Bonuses:
	var result := Bonuses.new()
	result.multiplier += _bonus("multiplier", levels)
	result.exponent = _bonus("exponent", levels)
	result.speed = _speed_factor(levels)
	result.ascension_gain += _bonus("ascension_gain", levels)
	return result


func _bonus(effect: String, levels: Dictionary[String, int]) -> float:
	var upgrade: UpgradeConfig = _by_effect.get(effect)
	return 0.0 if upgrade == null else levels.get(upgrade.id, 0) * upgrade.effect_per_level


func _speed_factor(levels: Dictionary[String, int]) -> float:
	var upgrade: UpgradeConfig = _by_effect.get("speed")
	if upgrade == null:
		return 1.0
	var level: int = levels.get(upgrade.id, 0)
	# Form grid-compatible factors in integer millionths so 1 + 7 * 0.1
	# reaches the same binary64 value as 1.7. Preserve off-grid configs.
	const SCALE := 1_000_000.0
	var units := roundf(upgrade.effect_per_level * SCALE)
	var total := SCALE + units * level
	if units / SCALE == upgrade.effect_per_level and total < BigNumber.EXACT_FLOAT_LIMIT:
		return total / SCALE
	return 1.0 + upgrade.effect_per_level * level
