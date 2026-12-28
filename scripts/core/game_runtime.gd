class_name GameRuntime
extends RefCounted

var _state: GameState
var _clock: GameClock
var _income: EconomyIncomeSystem
var _rune_production: RuneProductionSystem
var _failed: bool = false


func _init(
		state: GameState, clock: GameClock, income: EconomyIncomeSystem,
		rune_production: RuneProductionSystem
) -> void:
	_state = state
	_clock = clock
	_income = income
	_rune_production = rune_production


func advance(elapsed: float) -> int:
	if _failed or not is_finite(elapsed) or elapsed <= 0.0:
		return 0
	_clock.accumulate(elapsed)
	var committed := 0
	while _clock.has_step():
		if not _step():
			_failed = true
			break
		_clock.consume_step()
		committed += 1
	return committed


func has_failed() -> bool:
	return _failed


func snapshot() -> Dictionary:
	return _state.snapshot()


func _step() -> bool:
	var step_seconds := _clock.step_seconds
	var speed := _rune_production.speed(_state.rune.level)
	var essence := _income.essence_after_tick(_state.economy, _state.rune.power, speed, step_seconds)
	if essence == null:
		return false
	var rune := _rune_production.after_tick(_state.rune, speed * step_seconds)
	if rune == null:
		return false

	_state.economy.essence = essence
	_state.rune = rune
	return true
