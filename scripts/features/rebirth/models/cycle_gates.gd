class_name CycleGates
extends RefCounted


class Gate:
	var threshold: BigNumber
	var second: BigNumber
	var third: BigNumber
	var all_ascended: int
	var subset_ascended: int
	var subset_size: int
	var requires: String
	var reward: int
	var second_factor: float
	var third_factor: float

	func _init(row: Dictionary, settings: Dictionary, scale: BigNumber) -> void:
		threshold = row.threshold.mul(scale)
		second = threshold.mul(settings.reward_step)
		third = second.mul(settings.reward_step)
		all_ascended = row.all_ascended
		subset_ascended = row.subset_ascended
		subset_size = row.subset_size
		requires = row.requires
		reward = row.reward
		second_factor = settings.second_factor
		third_factor = settings.third_factor


# Gates by completed Breakthroughs, then by cycle.
var _stages: Array[Array] = []


func _init(rows: Dictionary, settings: Dictionary, growth: BigNumber, final_stage: int) -> void:
	for stage: int in final_stage + 1:
		var scale := growth.pow(float(stage))
		var gates: Array[Gate] = []
		for row: Dictionary in rows.values():
			gates.append(Gate.new(row, settings, scale))
		_stages.append(gates)


func next(ts: int, breakthroughs: int) -> Gate:
	var gates: Array = _stages[clampi(breakthroughs, 0, _stages.size() - 1)]
	return gates[mini(ts, gates.size() - 1)]


func transcendence_open(ts: int) -> bool:
	return ts >= _stages[0].size()
