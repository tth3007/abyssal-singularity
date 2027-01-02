extends Node

const VIEW: PackedScene = preload("res://scenes/ui/linh_an/linh_an_view.tscn")
const OFFLINE_POPUP_MIN_MS := 60_000

var session: LinhAnSession
var time_source: TimeSource
var save_root := "user://core_v3"
# Injection for isolated QA capture/tests; not a player-facing QA tool.
var qa_profile := false
var store_override: LinhAnStore
var view: LinhAnView
var status: LinhAnStatusView
var gm: LinhAnQaView
var _gm_enabled := false
var _config: LinhAnConfig
var _recovering := false
var _waiting_offline := false
var _current_receipt: LinhAnOfflineResult
var _receipt_queue: Array[LinhAnOfflineResult] = []
var _exiting := false


func _ready() -> void:
	get_tree().quit_on_go_back = false
	get_tree().auto_accept_quit = false
	# The portrait project renders the UI; touch emulates mouse buttons while
	# scroll containers also receive native touch drags.
	status = LinhAnStatusView.new()
	add_child(status)
	status.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	status.retry_requested.connect(_retry)
	status.exit_requested.connect(_exit_requested)
	status.acknowledged.connect(_acknowledge_offline)
	_start()


func _start() -> void:
	var loaded := LinhAnConfigLoader.load_file()
	if loaded.config == null:
		_show_recovery("Không đọc được cấu hình V3.\nVui lòng thử lại.")
		return
	_config = loaded.config
	if time_source == null:
		time_source = SystemTimeSource.new()
	var clock := SessionClock.new(time_source)
	var store := store_override if store_override != null else LinhAnStore.new(_config, qa_profile, save_root)
	# The export feature is the only non-test activation. Never switch an
	# existing session or let a command-line parameter select the profile.
	_gm_enabled = OS.has_feature("qa") or (qa_profile and store_override is LinhAnQaStore)
	if _gm_enabled:
		var qa_store := store_override as LinhAnQaStore
		if qa_store == null:
			qa_store = LinhAnQaStore.new(_config)
		session = LinhAnQaSession.new(_config, clock, qa_store)
	else:
		session = LinhAnSession.new(_config, clock, store)
	if not session.start():
		_show_recovery("Không đọc hoặc ghi được save V3.\nVui lòng thử lại.")
		return
	_show_game()
	print("Core V3 ready | Linh An config: %d sigils | UTC %d | elapsed %d ms" % [
		_config.sigils.size(), clock.utc_seconds(), clock.elapsed_ms()
	])


func _show_game() -> void:
	_recovering = false
	status.hide()
	if view == null:
		view = VIEW.instantiate() as LinhAnView
		add_child(view)
		move_child(status, get_child_count() - 1)
		var adapter := LinhAnUIAdapter.new(_config, session.snapshot, session.quote, _intent)
		view.bind(adapter, _gm_enabled)
		view.gm_requested.connect(_open_gm, CONNECT_DEFERRED)
		view.exit_requested.connect(_exit_requested)
		view.intent_failed.connect(func(_action: String) -> void: _sync_warning())
	view.set_blocking_overlay(gm != null)
	view.refresh(true)
	if gm != null:
		gm.refresh()
	_sync_warning()
	var receipt := session.take_offline_result()
	if receipt != null and receipt.has_rewards() and receipt.elapsed_ms >= OFFLINE_POPUP_MIN_MS:
		_receipt_queue.append(receipt)
	if _current_receipt == null and not _receipt_queue.is_empty():
		_current_receipt = _receipt_queue.pop_front()
	if _current_receipt != null:
		_close_gm()
		_waiting_offline = true
		view.set_blocking_overlay(true)
		status.show_offline(_current_receipt, _config)


func _intent(action: String, id: String, selection: int) -> bool:
	if session == null or _recovering or _waiting_offline or gm != null:
		return false
	var success := false
	match action:
		"upgrade": success = session.upgrade(id)
		"ascend": success = session.ascend(id)
		"unlock": success = session.unlock(id, selection)
		"claim": success = session.claim(id, selection)
		"exchange": success = session.exchange(id)
		"exchange_all": success = session.exchange_all()
		"percent": success = session.set_percent(selection)
		"keep": success = session.set_keep(bool(selection))
		"mode": success = session.set_buy_mode(selection)
		"focus": success = session.set_focus(id)
	_sync_warning()
	return success


func _open_gm() -> void:
	if not _gm_enabled or _recovering or _waiting_offline or gm != null or not session is LinhAnQaSession:
		return
	if not view.settings_open():
		return
	gm = LinhAnQaView.new()
	gm.bind(_config, session as LinhAnQaSession)
	gm.close_requested.connect(_close_gm, CONNECT_DEFERRED)
	gm.state_changed.connect(_gm_changed)
	gm.offline_simulated.connect(func() -> void:
		gm.set_action_blocked(true)
		_gm_offline.call_deferred()
	)
	view.mount_gm(gm)


func _gm_changed() -> void:
	view.refresh(true)
	_sync_warning()


func _close_gm() -> void:
	if gm == null:
		return
	view.unmount_gm(gm)
	gm = null
	view.refresh(true)


func _gm_offline() -> void:
	if gm == null or _recovering or _waiting_offline:
		return
	_close_gm()
	_show_game()


func _show_recovery(message: String, title := "Không thể mở game") -> void:
	_close_gm()
	_recovering = true
	_waiting_offline = false
	if view != null:
		view.set_blocking_overlay(true)
	status.show_recovery(message, title)


func _retry() -> void:
	if not _recovering:
		return
	if session != null and view != null:
		# Retry from the same staged pause boundary; do not re-read/re-credit
		# an already committed save or advance foreground while blocked.
		if (session.paused or session.suspend()) and session.resume():
			_show_game()
		else:
			_show_recovery("Không thể tiếp tục phiên chơi.\nVui lòng thử lại.", "Không thể lưu game")
	else:
		_start()


func _acknowledge_offline() -> void:
	if not _waiting_offline:
		return
	_waiting_offline = false
	_current_receipt = null
	if not _receipt_queue.is_empty():
		_show_game()
		return
	# Only the last receipt exposes gameplay. Arm the shared tap-through
	# guard before removing the status layer, not between queued receipts.
	view.guard_after_overlay_dismissal()
	status.hide()
	view.set_blocking_overlay(false)
	view.refresh(true)


func _sync_warning() -> void:
	if view != null and session != null:
		view.set_save_warning(not session.save_error.is_empty())


func _process(_delta: float) -> void:
	if session != null and not _recovering and not _exiting:
		session.tick()
		_sync_warning()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_WM_GO_BACK_REQUEST:
			_handle_back()
		NOTIFICATION_WM_CLOSE_REQUEST:
			_exit_requested()
		NOTIFICATION_APPLICATION_PAUSED:
			if session != null and not _recovering:
				session.suspend()
				_sync_warning()
		NOTIFICATION_APPLICATION_RESUMED:
			if session == null or _recovering:
				return
			var was_paused := session.paused
			if not session.resume():
				_show_recovery("Không thể tiếp tục phiên chơi.\nVui lòng thử lại.", "Không thể lưu game")
			elif was_paused:
				_show_game()


func _handle_back() -> void:
	if _recovering or _waiting_offline:
		return
	if gm != null:
		gm.handle_back()
		return
	if view != null:
		view.handle_back()


func _exit_requested() -> void:
	if not _recovering and session != null and not session.suspend():
		_show_recovery("Không thể lưu trước khi thoát.\nVui lòng thử lại.", "Không thể lưu game")
		return
	# Recovery 'Thoát' must not replace an invalid/uncommitted save.
	_exiting = true
	get_tree().quit()


func _exit_tree() -> void:
	if session != null and not _recovering:
		session.suspend()
