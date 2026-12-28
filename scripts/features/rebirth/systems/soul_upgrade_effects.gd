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
	result.speed += _bonus("speed", levels)
	result.ascension_gain += _bonus("ascension_gain", levels)
	return result


func _bonus(effect: String, levels: Dictionary[String, int]) -> float:
	var upgrade: UpgradeConfig = _by_effect.get(effect)
	return 0.0 if upgrade == null else levels.get(upgrade.id, 0) * upgrade.effect_per_level
