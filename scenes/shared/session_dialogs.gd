class_name SessionDialogs
extends Control

var _game: GameManagerNode
var _dialog: PresentationDialog
var _threshold: Dictionary
var _entry: Dictionary
var _mode := ""
var _busy := false
var _seconds := 0
var _gain: Dictionary
var _error := ""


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


func preview_ascension(entry: Dictionary) -> void:
	if is_open():
		return
	_entry = entry
	_mode = "ascension"
	refresh()


func preview_rebirth() -> void:
	if is_open():
		return
	_mode = "rebirth"
	refresh()


func refresh() -> void:
	match _mode:
		"ascension":
			_render_preview(ResetPreview.ascension(_game, _entry))
		"rebirth":
			_render_preview(ResetPreview.rebirth(_game, _threshold))
		"reward":
			_dialog.show_details(tr("layer.rebirth"), tr("reset.committed_reward") % UiParts.number(_gain),
				preload("res://assets/ui/icons/soul_shards.png"), false, true)
		"offline":
			_dialog.show_details(tr("offline.title"), OfflineReport.details(_seconds, _gain),
				preload("res://assets/ui/icons/essence.png"), false, true)


func _render_preview(quote: Dictionary) -> void:
	var body: String = quote.body
	if not _error.is_empty():
		body += "\n\n" + _error
	_dialog.show_details(quote.title, body, quote.icon, quote.ready and not _busy, false)


func _confirm() -> void:
	if _busy or _game.is_catching_up() or _mode not in ["ascension", "rebirth"]:
		return
	_busy = true
	refresh()
	var was_ascension := _mode == "ascension"
	var result := _game.ascend(_entry.id) if was_ascension else _game.rebirth()
	_busy = false
	if result.ok and was_ascension:
		_close()
	elif not result.ok:
		_error = ResetPreview.error_text(result)
		refresh()


func _received_rebirth(reward: Dictionary) -> void:
	_gain = reward
	_mode = "reward"
	refresh()


func _received_offline(seconds: int, gain: Dictionary) -> void:
	_seconds = seconds
	_gain = gain
	_mode = "offline"
	refresh()


func _close() -> void:
	_mode = ""
	_error = ""
	_dialog.hide()
