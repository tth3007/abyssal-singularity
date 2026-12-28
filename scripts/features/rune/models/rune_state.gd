class_name RuneState
extends RefCounted

var unlocked: bool = true
var level: int = 1
var ascension: int = 0
var power: BigNumber
var phase: float
var mastery: BigNumber


func _init(
		initial_power: BigNumber, initial_phase: float = 0.0, initial_mastery: BigNumber = null
) -> void:
	power = initial_power
	phase = initial_phase
	mastery = initial_mastery if initial_mastery != null else BigNumber.new()


static func initial(config: RuneConfig) -> RuneState:
	var rune := RuneState.new(config.base_power)
	rune.unlocked = config.id == "blood"
	return rune


func reset_progress(base_power: BigNumber, next_unlocked: bool, next_ascension: int) -> RuneState:
	var rune := RuneState.new(base_power, 0.0, mastery)
	rune.unlocked = next_unlocked
	rune.ascension = next_ascension
	return rune


func snapshot() -> Dictionary:
	return {
		"unlocked": unlocked,
		"level": level,
		"ascension": ascension,
		"power": power.serialize(),
		"phase": phase,
		"mastery": mastery.serialize(),
	}
