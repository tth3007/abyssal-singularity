extends Control


# Select the QA extension on the existing scene node before its _ready.
func _enter_tree() -> void:
	if GameBootstrap.qa_enabled():
		$MainShell.set_script(load("res://scripts/features/qa/ui/qa_shell.gd"))


func _ready() -> void:
	GameBootstrap.start(GameManager)
	var catalog := GameManager.ui_catalog()
	var preferences := PresentationPreferences.new(GameBootstrap.save_directory if GameManager.is_started() else "")
	$MainShell.bind(GameManager, catalog, GameBootstrap.rune_visuals(catalog), preferences)
