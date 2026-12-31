extends Control


func _ready() -> void:
	GameBootstrap.start(GameManager)
	var catalog := GameManager.ui_catalog()
	var preferences := PresentationPreferences.new(GameBootstrap.save_directory)
	$MainShell.bind(GameManager, catalog, GameBootstrap.rune_visuals(catalog), preferences)
	if GameBootstrap.qa_enabled() and GameManager.is_started():
		var controller: Node = load("res://scripts/features/qa/ui/qa_controller.gd").new()
		add_child(controller)
		controller.call("bind", $MainShell)
