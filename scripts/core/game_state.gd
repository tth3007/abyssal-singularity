class_name GameState
extends RefCounted

# Progression and settings retain their schema-v1 representation.
var soul_upgrades: Dictionary[String, int] = {}
var resonance_links: Array[String] = []
var rebirth_count: int = 0
var buy_mode := "x1"
var reduced_motion := false

var economy: EconomyState
var runes: Dictionary[String, RuneState]


func _init(economy_state: EconomyState, rune_states: Dictionary[String, RuneState]) -> void:
	economy = economy_state
	runes = rune_states


func ordered_rune_ids() -> Array[String]:
	var ids := runes.keys()
	ids.sort()
	return ids


func snapshot() -> Dictionary:
	var rune_snapshots := {}
	for id: String in ordered_rune_ids():
		rune_snapshots[id] = runes[id].snapshot()
	return {
		"economy": economy.snapshot(), "runes": rune_snapshots,
		"soul_upgrades": soul_upgrades.duplicate(), "rebirth_count": rebirth_count,
	}


func simulation_copy() -> GameState:
	# BigNumber operations and Rune ticks return new objects. Commands that
	# mutate Rune fields in place are locked for the entire simulation.
	var wallet := EconomyState.new()
	wallet.essence = economy.essence
	wallet.soul_shards = economy.soul_shards
	var staged := GameState.new(wallet, runes.duplicate())
	staged.soul_upgrades = soul_upgrades.duplicate()
	staged.resonance_links = resonance_links.duplicate()
	staged.rebirth_count = rebirth_count
	staged.buy_mode = buy_mode
	staged.reduced_motion = reduced_motion
	return staged
