extends RefCounted

const SAVED := SaveResult.Code.SAVED
const FAILED := SaveResult.Code.IO_ERROR
var _game: GameManagerNode
var _notice: ShellNotice
var _saves: FaultyStorage
var _now: int
var _events: Array[int] = []
var _failures := PackedStringArray()


class FaultyStorage extends SaveService:
	var attempts := 0
	var fail_at := 0

	func _write_temp(bytes: PackedByteArray) -> bool:
		attempts += 1
		return attempts != fail_at and super._write_temp(bytes)


func run(tree: SceneTree, directory: String) -> PackedStringArray:
	GameBootstrap.save_directory = directory.path_join("notifications/qa")
	if tree.change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene")) != OK:
		return ["Could not launch the QA scene for save notifications."]
	await tree.scene_changed
	var shell := tree.current_scene.get_node("MainShell") as MainShell
	_game = shell._game
	_game.set_process(false)
	_notice = shell._notice_popup
	if shell._session.command("scenario", "phantom-ready") != "":
		return ["Could not load the isolated Phantom scenario."]
	_now = _game._clock.checkpoint
	_game._clock._utc_now = func() -> int: return _now
	_saves = FaultyStorage.new(_game._saves._codec, GameBootstrap.save_directory)
	if _saves.load_game().code != SaveResult.Code.LOADED:
		return ["Could not read the QA scenario."]
	_game._saves = _saves
	_game.save_succeeded.connect(_on_success)
	_game.save_failed.connect(func(code: SaveResult.Code) -> void: _events.append(code))
	_progression()
	_automation()
	_resume()
	return _failures


func _on_success() -> void:
	_check(not _game._mutating, "Save success was published during a mutation.")
	_events.append(SAVED)


func _expect(expected: Array, key: String, context: String) -> void:
	_check(_events == expected, context + " unexpected save events " + str(_events))
	_check(_notice.key == key and _notice.visible == (not key.is_empty()), context + " wrong notice")
	_events.clear()


func _progression() -> void:
	var quote := _game.phantoms.preview_purchase("rune")
	_saves.fail_at = _saves.attempts + 1
	_check(_game.phantoms.purchase(quote).error_code == ProgressionResult.Code.SAVE_FAILED, "Purchase must roll back.")
	_expect([FAILED], "status.save_failed", "Failed purchase")
	_check(_game.phantoms.purchase(quote).ok, "Purchase retry must commit.")
	_expect([SAVED], "", "Direct progression")
	_check(_game.phantoms.set_enabled("rune", true).ok, "Phantom already enabled.")
	_expect([], "", "No-op without a write")


func _automation() -> void:
	var level := _game._state.runes.blood.level
	_saves.fail_at = _saves.attempts + 1
	_game._process(0.25)
	_expect([FAILED], "status.save_failed", "Failed Phantom tick")
	_game._process(0.25)
	_expect([SAVED], "", "Phantom retry before autosave")
	_check(_game._state.runes.blood.level == level + 1 and _game._since_save == 0.25, "One automatic level committed.")
	_notice.show_key("status.locked")
	_game._process(2.0)
	_expect([SAVED, SAVED], "status.locked", "Two commits in one frame")
	_saves.fail_at = _saves.attempts + 2
	_game._process(2.0)
	_expect([SAVED, FAILED], "status.save_failed", "Later failure in the same frame")
	_game._process(0.25)
	_expect([SAVED], "", "Next frame recovery")


func _resume() -> void:
	_saves.fail_at = _saves.attempts + 1
	_game.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	_expect([FAILED], "status.save_failed", "Pause")
	_now += 60
	_game.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	_saves.fail_at = _saves.attempts + 1
	_game._process(0.0)
	_expect([FAILED], "status.save_failed", "Offline failure")
	_check(_game.save_game() == SaveResult.Code.UNAVAILABLE, "Blocked save must remain unavailable.")
	_expect([], "status.save_failed", "Blocked retry")
	_game.retry_offline()
	_game._process(0.0)
	_expect([SAVED], "", "Offline retry")
	_check(not _game.is_catching_up() and _game._clock.checkpoint == _now, "Offline checkpoint committed.")
	_game.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	_expect([SAVED], "", "Next pause")
	_notice.show_key("status.start_failed", true)
	_now += 60
	_game.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	_game._process(0.0)
	_expect([SAVED], "status.start_failed", "Successful resume preserving other notices")


func _check(ok: bool, message: String) -> void:
	if not ok:
		_failures.append(message)
