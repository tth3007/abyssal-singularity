class_name GameManagerNode
extends Node

signal state_changed

var _runtime: GameRuntime
var _advancing: bool = false


func start(runtime: GameRuntime) -> void:
	if is_started() or runtime == null:
		return
	_runtime = runtime
	set_process(true)


func is_started() -> bool:
	return _runtime != null


func snapshot() -> Dictionary:
	return _runtime.snapshot() if is_started() else {}


func _ready() -> void:
	set_process(is_started())


func _process(delta: float) -> void:
	if not is_started() or _advancing:
		return
	_advancing = true
	var committed := _runtime.advance(delta)
	if committed > 0:
		state_changed.emit()
	if _runtime.has_failed():
		set_process(false)
		push_error("Game simulation stopped after a tick could not be committed.")
	_advancing = false
