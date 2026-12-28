class_name GameState
extends RefCounted

var economy: EconomyState
var rune: RuneState
var _rune_id: String


func _init(economy_state: EconomyState, starting_rune_id: String, rune_state: RuneState) -> void:
	economy = economy_state
	_rune_id = starting_rune_id
	rune = rune_state


func snapshot() -> Dictionary:
	return {
		"economy": economy.snapshot(),
		"runes": {_rune_id: rune.snapshot()},
	}
