class_name ConfigCatalog
extends RefCounted

var _tables: Dictionary

var phantoms: PhantomSystem:
	get: return _tables.phantoms
var dark_hall: DarkHallSystem:
	get: return _tables.dark_hall
var purification: PurificationSystem:
	get: return _tables.purification
var breakthrough: BreakthroughHandler:
	get: return _tables.breakthrough
var talents: TalentSystem:
	get: return _tables.talents
var awakening_enabled: bool:
	get: return _tables.awakening_enabled
var awakening: AwakeningConfig:
	get: return _tables.awakening
var cycle_gates: CycleGates:
	get: return _tables.cycle_gates
var game: GameConfig:
	get: return _tables.game
var offline: OfflineConfig:
	get: return _tables.offline
var economy: EconomyConfig:
	get: return _tables.economy
var ascension: AscensionConfig:
	get: return _tables.ascension
var rebirth: RebirthConfig:
	get: return _tables.rebirth
var max_resonance_links: int:
	get: return _tables.max_resonance_links


func _init(tables: Dictionary) -> void:
	_tables = tables.duplicate()
	_tables.make_read_only()


func rune_ids() -> PackedStringArray:
	return PackedStringArray(_tables.runes.keys())


func rune(id: String) -> RuneConfig:
	return _tables.runes.get(id)


func upgrade(id: String) -> UpgradeConfig:
	return _tables.upgrades.get(id)


func upgrades() -> Array[UpgradeConfig]:
	var result: Array[UpgradeConfig] = []
	result.assign(_tables.upgrades.values())
	return result


func resonance_pair(id: String) -> ResonancePairConfig:
	return _tables.pairs.get(id)


func resonance_pairs() -> Array[ResonancePairConfig]:
	var result: Array[ResonancePairConfig] = []
	result.assign(_tables.pairs.values())
	return result


func mastery_milestones() -> Array[MasteryMilestoneConfig]:
	var result: Array[MasteryMilestoneConfig] = []
	result.assign(_tables.milestones.values())
	return result


func mastery_milestone(id: String) -> MasteryMilestoneConfig:
	return _tables.milestones.get(id)
