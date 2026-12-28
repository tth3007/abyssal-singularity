extends Control


func _ready() -> void:
	GameBootstrap.start(GameManager)
	var catalog := GameManager.ui_catalog()
	$MainShell.bind(GameManager, catalog, GameBootstrap.rune_visuals(catalog))
