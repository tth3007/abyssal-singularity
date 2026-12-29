extends Control


func _ready() -> void:
	GameBootstrap.start(GameManager)
	var catalog := GameManager.ui_catalog()
	var preferences := PresentationPreferences.new(GameBootstrap.save_directory)
	$MainShell.bind(GameManager, catalog, GameBootstrap.rune_visuals(catalog), preferences)
