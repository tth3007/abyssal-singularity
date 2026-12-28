class_name GameState
extends RefCounted

# Persist these schema-v1 fields even before the corresponding commands ship.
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
	return {"economy": economy.snapshot(), "runes": rune_snapshots}
