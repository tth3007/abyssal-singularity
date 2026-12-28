class_name GameBootstrap
extends RefCounted

static func start(manager: GameManagerNode) -> void:
	if manager.is_started():
		return
	var service := ConfigService.new()
	var catalog := service.load_catalog()
	if catalog == null:
		for error: String in service.errors():
			push_error(error)
		return
	manager.start(catalog)
