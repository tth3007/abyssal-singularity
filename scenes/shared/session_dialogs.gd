class_name SessionDialogs
extends Control

signal modal_changed(open: bool)

var _game: GameManagerNode
var _dialog: PresentationDialog
var _threshold: Dictionary
var _rebirth_quote: Dictionary
var _entry: Dictionary
var _shop_view: Dictionary
var _upgrade_id := ""
var _mode := ""
var _busy := false
var _seconds := 0
var _gain: Dictionary
var _error := ""
var _quit_on_back := true


func bind(game: GameManagerNode, threshold: Dictionary) -> void:
	_game = game
	_threshold = threshold
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	_dialog = PresentationDialog.new()
	add_child(_dialog)
	_dialog.confirmed.connect(_confirm)
	_dialog.dismissed.connect(_close)
	_game.rebirth_completed.connect(_received_rebirth)
	_game.offline_completed.connect(_received_offline)


func is_open() -> bool:
	return not _mode.is_empty()


func show_loading(fraction: float) -> void:
	if _mode != "loading":
		_open("loading")
	_dialog.show_loading(fraction)


func dismiss_loading() -> void:
	if _mode == "loading":
		_close()


func preview_ascension(entry: Dictionary) -> void:
	if is_open():
		return
	_entry = entry
	_open("ascension")
	refresh()


func preview_rebirth() -> void:
	if is_open() or not _rebirth_quote.get("ok", false):
		return
	_open("rebirth")
	refresh()


func preview_shop(id: String) -> void:
	if is_open() or _shop_action(id).is_empty():
		return
	_upgrade_id = id
	_open("shop")
	refresh()


func refresh(quote: Dictionary = {}, view: Dictionary = {}) -> void:
	if not quote.is_empty():
		_rebirth_quote = quote
	if view.has("shop_actions"):
		_shop_view = view
	match _mode:
		"ascension":
			_render_preview(ResetPreview.ascension(_game, _entry))
		"rebirth":
			_render_preview(ResetPreview.rebirth(_game, _threshold))
		"shop":
			var action := _shop_action(_upgrade_id)
			if not action.is_empty():
				_render_preview(SoulUpgradePreview.details(action, _shop_view.economy.soul_shards, _shop_view.active))
		"reward":
			_dialog.show_details(tr("layer.rebirth"), tr("reset.committed_reward") % UiParts.number(_gain),
				preload("res://assets/ui/icons/soul_shards.png"), false, PresentationDialog.Mode.REPORT)
		"offline":
			_dialog.show_offline(OfflineReport.duration(_seconds), UiParts.localized_number(_gain))


func _shop_action(id: String) -> Dictionary:
	for action: Dictionary in _shop_view.get("shop_actions", []):
		if action.id == id:
			return action
	return {}


func _render_preview(quote: Dictionary) -> void:
	_dialog.show_comparison(quote, _error, _busy)


func _confirm() -> void:
	if _busy or _dialog._confirm.disabled or _game.is_catching_up():
		return
	if _mode not in ["ascension", "rebirth"]:
		return
	_busy = true
	refresh()
	var result: ProgressionResult
	match _mode:
		"ascension":
			result = _game.ascend(_entry.id)
		"rebirth":
			result = _game.rebirth()
	_busy = false
	if not result.ok:
		_error = ResetPreview.error_text(result)
		refresh()
	elif _mode != "reward":
		_close()


func _received_rebirth(reward: Dictionary) -> void:
	_gain = reward
	_open("reward")
	refresh()


func _received_offline(seconds: int, gain: Dictionary) -> void:
	_seconds = seconds
	_gain = gain
	_open("offline")
	refresh()


func set_insets(insets: Vector4) -> void:
	_dialog.set_insets(insets)


func _open(mode: String) -> void:
	var was_open := is_open()
	_mode = mode
	_error = ""
	if not was_open:
		modal_changed.emit(true)
		_quit_on_back = get_tree().is_quit_on_go_back()
		get_tree().set_quit_on_go_back(false)


func _close(restore_back: bool = true) -> void:
	if not is_open() or _busy or (_mode == "loading" and _game.is_catching_up()):
		return
	_mode = ""
	_error = ""
	_dialog.hide()
	if restore_back:
		_restore_back_behavior()
	modal_changed.emit(false)


func _input(event: InputEvent) -> void:
	if not is_open():
		return
	if _mode == "loading":
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
	elif event.is_action_pressed(&"ui_accept") and get_viewport().gui_get_focus_owner() == null:
		var safe_action := _dialog._cancel if _dialog._cancel.is_visible_in_tree() else _dialog._close
		safe_action.grab_focus()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_open() and _mode != "loading":
		_close(false)
		_restore_back_behavior.call_deferred()


func _restore_back_behavior() -> void:
	if not is_open():
		get_tree().set_quit_on_go_back(_quit_on_back)


func _exit_tree() -> void:
	if is_open():
		get_tree().set_quit_on_go_back(_quit_on_back)
