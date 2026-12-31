extends Node

const SESSION := preload("res://scripts/core/qa/qa_session.gd")
const SHELL := preload("res://scripts/features/qa/ui/qa_shell.gd")
const SCENE := preload("res://scenes/shared/main_shell.tscn")

var normal: MainShell
var test: SHELL
var session: SESSION
var _locale: String


func bind(shell: MainShell) -> void:
	normal = shell
	name = "GmController"
	SHELL.shortcut(normal._runes._orbit, _enter)
	var marker := UiParts.label("gm.real", 12, true)
	marker.name = "RealSave"
	marker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	normal._stack.add_child(marker)
	normal._stack.move_child(marker, 0)


func _enter() -> void:
	if session != null or normal._dialog.is_open() or not GameBootstrap.qa_enabled():
		return
	var candidate := SESSION.new()
	if not candidate.enter(normal._game, PresentationPreferences.FILE_NAME):
		candidate.free()
		normal._show_notice("status.save_failed")
		return
	_locale = TranslationServer.get_locale()
	session = candidate
	add_child(session)
	normal._stat_popover.dismiss(true)
	normal.hide()
	normal.process_mode = Node.PROCESS_MODE_DISABLED
	var node := SCENE.instantiate()
	node.set_script(SHELL)
	test = node
	normal.get_parent().add_child(test)
	var catalog := session.ui_catalog()
	var prefs := PresentationPreferences.new(GameBootstrap.save_directory.path_join(SESSION.FOLDER))
	test.bind(session, catalog, GameBootstrap.rune_visuals(catalog), prefs)
	test.install(session, _leave)


func _leave() -> void:
	if test._dialog.is_open() or not session.leave():
		test.page.feedback("status.save_failed")
		return
	test.restore_back()
	test.hide()
	test.process_mode = Node.PROCESS_MODE_DISABLED
	test.queue_free()
	session.queue_free()
	test = null
	session = null
	normal.process_mode = Node.PROCESS_MODE_INHERIT
	normal.show()
	normal._notice = ""
	normal._set_language(_locale)
