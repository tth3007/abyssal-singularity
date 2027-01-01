class_name TalentSystem
extends RefCounted

const NO_PREREQUISITE := "none"
const BRANCHES := ["destruction", "chronomancer", "necromancer", "architect"]
const PURCHASE := "purchase"
const RESPEC := "respec"

var unlock_ts: int
var _initial_points: int
var _points_interval: int
var _points_per_breakthrough: int
var _max_points: int
var _nodes: Dictionary


class Effects:
	var gain := 1.0
	var ascended_gain := 0.0
	var gain_ascension := 1
	var speed := 1.0
	var long_speed := 0.0
	var long_period := INF
	var soul := 1.0
	var exponent := 0.0

	func gain_for(ascension: int) -> float:
		return gain + (ascended_gain if ascension >= gain_ascension else 0.0)

	func speed_for(period: float) -> float:
		return speed + (long_speed if period >= long_period else 0.0)


func _init(settings: Dictionary, nodes: Dictionary) -> void:
	unlock_ts = settings.unlock_ts
	_initial_points = settings.initial_points
	_points_interval = settings.points_interval
	_points_per_breakthrough = settings.points_per_breakthrough
	_max_points = settings.max_points
	_nodes = nodes.duplicate(true)


# A completed Breakthrough proves that the gate was reached before.
func unlocked(ts: int, breakthroughs: int) -> bool:
	return ts >= unlock_ts or breakthroughs > 0


func budget(ts: int, breakthroughs: int) -> int:
	if not unlocked(ts, breakthroughs):
		return 0
	@warning_ignore("integer_division")
	var cycle_points := maxi(0, ts - unlock_ts) / _points_interval
	return mini(_max_points, _initial_points + breakthroughs * _points_per_breakthrough + cycle_points)


# A reset returns the points earned by extra cycles. Nodes are stored in purchase
# order, so dropping the newest ones always leaves every prerequisite in place.
func retained(ts: int, breakthroughs: int, allocations: Array[String]) -> Array[String]:
	return allocations.slice(0, budget(ts, breakthroughs))


func valid_allocations(ts: int, breakthroughs: int, allocations: Variant) -> bool:
	if not allocations is Array or allocations.size() > budget(ts, breakthroughs):
		return false
	var seen := {}
	for id: Variant in allocations:
		if not id is String or not _nodes.has(id) or seen.has(id):
			return false
		seen[id] = true
	for id: String in allocations:
		var prerequisite: String = _nodes[id].prerequisite
		if prerequisite != NO_PREREQUISITE and not seen.has(prerequisite):
			return false
	return true


func quote(ts: int, breakthroughs: int, revision: int, allocations: Array[String], action: String, id: String) -> TalentQuote:
	var code := _validate(ts, breakthroughs, allocations, action, id)
	return TalentQuote.new(code, action, id, ts, revision)


func _validate(ts: int, breakthroughs: int, allocations: Array[String], action: String, id: String) -> ProgressionResult.Code:
	var points := budget(ts, breakthroughs)
	if points == 0:
		return ProgressionResult.Code.LOCKED
	if not valid_allocations(ts, breakthroughs, allocations):
		return ProgressionResult.Code.INVALID_TARGET
	if action == RESPEC:
		return ProgressionResult.Code.OK if id.is_empty() and not allocations.is_empty() \
			else ProgressionResult.Code.INVALID_TARGET
	if action != PURCHASE or not _nodes.has(id):
		return ProgressionResult.Code.INVALID_TARGET
	if id in allocations:
		return ProgressionResult.Code.ALREADY_OWNED
	var prerequisite: String = _nodes[id].prerequisite
	if prerequisite != NO_PREREQUISITE and prerequisite not in allocations:
		return ProgressionResult.Code.LOCKED
	if allocations.size() == points:
		return ProgressionResult.Code.INSUFFICIENT_POINTS
	return ProgressionResult.Code.OK


func effects(allocations: Array[String], open_runes: int, active_pairs: int) -> Effects:
	var result := Effects.new()
	# Canonical node order keeps additive buckets independent of purchase order.
	for id: String in _nodes:
		if id not in allocations:
			continue
		var node: Dictionary = _nodes[id]
		var value: float = node.value
		match node.branch:
			"destruction":
				if node.condition > 0:
					result.ascended_gain = value
					result.gain_ascension = node.condition
				else:
					result.gain += value
			"chronomancer":
				if node.condition > 0:
					result.long_speed = value
					result.long_period = node.condition
				else:
					result.speed += value
			"necromancer":
				if open_runes >= node.condition:
					result.soul += value
			"architect":
				result.exponent += value if node.condition == 0 else value * mini(active_pairs, node.condition)
	return result


func catalog() -> Dictionary:
	var nodes := _nodes.duplicate(true)
	for node: Dictionary in nodes.values():
		if node.prerequisite == NO_PREREQUISITE:
			node.prerequisite = ""
	return {"unlock_ts": unlock_ts, "nodes": nodes}
