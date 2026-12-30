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

	func _init(row: Dictionary, step: BigNumber) -> void:
		threshold = row.threshold
		second = threshold.mul(step)
		third = second.mul(step)
		all_ascended = row.all_ascended
		subset_ascended = row.subset_ascended
		subset_size = row.subset_size
		requires = row.requires


var _rows: Array[Gate] = []


func _init(rows: Dictionary, step: BigNumber) -> void:
	for row: Dictionary in rows.values():
		_rows.append(Gate.new(row, step))


func next(ts: int) -> Gate:
	return _rows[mini(ts, _rows.size() - 1)]


func transcendence_open(ts: int) -> bool:
	return ts >= _rows.size()
