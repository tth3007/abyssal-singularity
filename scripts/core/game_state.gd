class_name GameState
extends RefCounted

# Progression and settings retain their schema-v1 representation.
var soul_upgrades: Dictionary[String, int] = {}
var resonance_links: Array[String] = []
var rebirth_count: int = 0
var breakthroughs := 0
var dark_matter := 0
var dark_hall_levels: Dictionary[String, int] = {}
var phantoms := PhantomState.new()
var matter_remainder := 0.0
var secret_seals := 0
var purification := PurificationState.new()
var awakening: AwakeningState
var talents: Array[String] = []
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


func unlocked_rune_ids() -> Dictionary[String, bool]:
	var unlocked: Dictionary[String, bool] = {}
	for id: String in runes:
		if runes[id].unlocked:
			unlocked[id] = true
	return unlocked


func snapshot() -> Dictionary:
	var rune_snapshots := {}
	for id: String in ordered_rune_ids():
		rune_snapshots[id] = runes[id].snapshot()
	var result := {
		"economy": economy.snapshot(), "runes": rune_snapshots,
		"soul_upgrades": soul_upgrades.duplicate(), "rebirth_count": rebirth_count,
		"resonance_links": resonance_links.duplicate(), "reduced_motion": reduced_motion,
	}
	if awakening != null:
		result["awakening"] = awakening.snapshot()
		result["singularity"] = singularity_snapshot()
		result["purification"] = purification.snapshot()
		result["dark_hall"] = dark_hall_levels.duplicate()
		result["phantoms"] = phantoms.snapshot()
	return result


func singularity_snapshot() -> Dictionary:
	return {"count": breakthroughs, "dark_matter": str(dark_matter),
		"matter_remainder": matter_remainder, "secret_seals": str(secret_seals)}


func revision_full() -> bool:
	return awakening != null and awakening.revision >= int(BigNumber.EXACT_FLOAT_LIMIT) - 1


func progression_copy() -> GameState:
	var staged := simulation_copy()
	if staged.awakening != null:
		staged.awakening.revision += 1
	return staged


func commit_progression(staged: GameState) -> void:
	economy = staged.economy
	runes = staged.runes
	soul_upgrades = staged.soul_upgrades
	rebirth_count = staged.rebirth_count
	breakthroughs = staged.breakthroughs
	dark_matter = staged.dark_matter
	dark_hall_levels = staged.dark_hall_levels
	phantoms = staged.phantoms
	buy_mode = staged.buy_mode
	matter_remainder = staged.matter_remainder
	secret_seals = staged.secret_seals
	purification = staged.purification
	resonance_links = staged.resonance_links
	reduced_motion = staged.reduced_motion
	awakening = staged.awakening
	talents = staged.talents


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
	staged.breakthroughs = breakthroughs
	staged.dark_matter = dark_matter
	staged.dark_hall_levels = dark_hall_levels.duplicate()
	staged.phantoms = phantoms.copy()
	staged.matter_remainder = matter_remainder
	staged.secret_seals = secret_seals
	staged.purification = purification.copy()
	if awakening != null:
		staged.awakening = awakening.copy()
	staged.talents = talents.duplicate()
	staged.buy_mode = buy_mode
	staged.reduced_motion = reduced_motion
	return staged
