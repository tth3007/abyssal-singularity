class_name GameManagerNode
extends Node

var _started: bool = false


func start() -> void:
	if _started:
		return
	_started = true


func is_started() -> bool:
	return _started
