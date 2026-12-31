class_name RuneSteps
extends RefCounted

# Both pricing and production need the same continuous index. Reject an
# entire rank if even its last level would lose integer resolution.
const LIMIT := int(BigNumber.EXACT_FLOAT_LIMIT) - 1
var _base: int
var _bonus: int


func _init(base_cap: int, cap_bonus: int) -> void:
	_base = base_cap
	_bonus = cap_bonus


@warning_ignore("integer_division")
func level_cap(rank: int) -> int:
	if rank < 0 or rank > LIMIT or _base < 1 or _base > LIMIT or _bonus < 0:
		return 0
	# At cap: (rank + 1) * (base - 1) + rank * (rank + 1) * bonus / 2.
	if _bonus > 0 and rank > LIMIT / _bonus:
		return 0
	var extra := rank * _bonus
	if extra > 2 * LIMIT / (rank + 1):
		return 0
	var remaining := LIMIT - extra * (rank + 1) / 2
	return _base + extra if _base - 1 <= remaining / (rank + 1) else 0


@warning_ignore("integer_division")
func index(level: int, rank: int) -> int:
	if level < 1 or level > level_cap(rank):
		return -1
	return level - 1 + rank * (_base - 1) + rank * _bonus * (rank - 1) / 2
