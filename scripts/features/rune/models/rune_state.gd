class_name RuneState
extends RefCounted

var unlocked: bool = true
var level: int = 1
var ascension: int = 0
# Base value for detached, unmodified rows. GameRuntime projects effective Power.
var base_power: BigNumber
var phase: float
var mastery: BigNumber
var _mastery_lifetime: BigNumber
var mastery_lifetime: BigNumber:
	get: return mastery if _mastery_lifetime == null else _mastery_lifetime
	set(value): _mastery_lifetime = value


func _init(
		initial_power: BigNumber, initial_phase: float = 0.0, initial_mastery: BigNumber = null
) -> void:
	base_power = initial_power
	phase = initial_phase
	mastery = initial_mastery if initial_mastery != null else BigNumber.new()


static func initial(config: RuneConfig) -> RuneState:
	var rune := RuneState.new(config.base_power)
	rune.unlocked = config.id == "blood"
	return rune


func reset_progress(next_unlocked: bool, next_ascension: int) -> RuneState:
	var rune := RuneState.new(base_power, 0.0, mastery)
	rune.mastery_lifetime = mastery_lifetime
	rune.unlocked = next_unlocked
	rune.ascension = next_ascension
	return rune


func snapshot() -> Dictionary:
	return {
		"unlocked": unlocked,
		"level": level,
		"ascension": ascension,
		"power": base_power.serialize(),
		"phase": phase,
		"mastery": mastery.serialize(),
		"mastery_lifetime": mastery_lifetime.serialize(),
	}
