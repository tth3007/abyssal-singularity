class_name GameManagerNode
extends Node

var _config: ConfigCatalog


func start(config: ConfigCatalog) -> void:
	if _config != null or config == null:
		return
	_config = config


func is_started() -> bool:
	return _config != null
