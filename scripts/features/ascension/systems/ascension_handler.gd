class_name AscensionHandler
extends RefCounted

var _level_cap: Callable


class Preview extends ProgressionResult:
	var next_ascension: int
	var current_level_cap: int
	var next_level_cap: int
	var speed_before: float
	var speed_after: float
	var power_before: BigNumber
	var power_after: BigNumber


func _init(level_cap: Callable) -> void:
	_level_cap = level_cap


func preview(unlocked: bool, level: int, ascension: int, max_rank: int,
		speed: Callable, power: Callable) -> Preview:
	if not unlocked:
		return Preview.new(ProgressionResult.Code.LOCKED, "Rune is locked.")
	var cap: int = _level_cap.call(ascension)
	if cap == 0 or level > cap:
		return _numeric_limit()
	if level < cap:
		return Preview.new(ProgressionResult.Code.BELOW_CAP, "Rune must reach its level cap.")
	if ascension >= max_rank:
		return Preview.new(ProgressionResult.Code.ASCENSION_CAP, "Rune is at its highest Ascension rank.")
	var next_cap: int = _level_cap.call(ascension + 1)
	if next_cap == 0:
		return _numeric_limit()
	var quote := Preview.new(ProgressionResult.Code.OK)
	quote.next_ascension = ascension + 1
	quote.current_level_cap = cap
	quote.next_level_cap = next_cap
	quote.speed_before = speed.call(level, ascension)
	quote.speed_after = speed.call(1, quote.next_ascension)
	quote.power_before = power.call(level, ascension)
	quote.power_after = power.call(1, quote.next_ascension)
	if quote.power_before == null or quote.power_after == null \
			or not is_finite(quote.speed_before) or not is_finite(quote.speed_after):
		return _numeric_limit()
	return quote


func _numeric_limit() -> Preview:
	return Preview.new(ProgressionResult.Code.NUMERIC_LIMIT, "Ascension exceeds numeric limits.")
