class_name SessionDialogs
extends Control

signal modal_changed(open: bool)

var close_page: Callable

var _game: GameManagerNode
var _formation_gate: int
var _dialog: PresentationDialog
var _breakthrough_quote: BreakthroughQuote
var _phantom_quote: PhantomQuote
var _phantom_panel: PhantomPurchasePanel
var _breakthrough_panel: BreakthroughPanel
var _rebirth_quote: RebirthQuote
var _requirements: RebirthRequirements
var _selector: FormationSelector
var _mastery: MasteryDetail
var _respec_quote: TalentQuote
var _entry: Dictionary
var _mode := ""
var _busy := false
var _seconds := 0
var _gain: Dictionary
var _error := ""
var _quit_on_back := true


func bind(game: GameManagerNode, config: Dictionary) -> void:
	_game = game
	_formation_gate = config.awakening.forms.tu_linh.ts
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	_dialog = PresentationDialog.new()
	add_child(_dialog)
	_phantom_panel = PhantomPurchasePanel.new()
	_dialog._extra.add_child(_phantom_panel)
	_phantom_panel.minimum_size_changed.connect(_layout_phantom.call_deferred)
	_breakthrough_panel = BreakthroughPanel.new()
	_dialog._extra.add_child(_breakthrough_panel)
	_breakthrough_panel.minimum_size_changed.connect(_layout_breakthrough.call_deferred)
	_requirements = RebirthRequirements.new()
	_dialog._extra.add_child(_requirements)
	_requirements.configure(config.awakening, config.talents.unlock_ts)
	_requirements.minimum_size_changed.connect(_layout_rebirth.call_deferred)
	_selector = FormationSelector.new()
	_selector.configure(game, config.awakening.forms)
	_selector.selected.connect(_select_form)
	_dialog._extra.add_child(_selector)
	_mastery = MasteryDetail.new()
	_mastery.dismissed.connect(_close)
	_dialog._extra.add_child(_mastery)
	_dialog.confirmed.connect(_confirm)
	_dialog.dismissed.connect(_close)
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


func show_rune_detail(entry: Dictionary, card: RuneCard) -> void:
	if is_open() and _mode != "rune_detail":
		return
	if _game.is_catching_up():
		return
	_entry = entry
	_open("rune_detail")
	if not card.minimum_size_changed.is_connected(_layout_rune_detail):
		card.minimum_size_changed.connect(_layout_rune_detail, CONNECT_DEFERRED)
	_dialog.show_panel(tr("rune.detail_title"), null, "", card)
	_layout_rune_detail.call_deferred()


func _layout_rune_detail() -> void:
	if _mode == "rune_detail" and _dialog.visible:
		_dialog._layout()


func allows_rune_action(kind: String) -> bool:
	if _mode == "rune_detail" and kind == "ascend":
		_close()
	return not is_open() or _mode == "rune_detail"


func preview_ascension(entry: Dictionary) -> void:
	if is_open():
		return
	_entry = entry
	_open("ascension")
	refresh()


func preview_breakthrough(read_only := false) -> void:
	if is_open() or _game.is_catching_up():
		return
	_breakthrough_quote = _game.preview_breakthrough()
	if _breakthrough_quote.ok or read_only:
		_open("breakthrough_milestones" if read_only else "breakthrough")
		_render_breakthrough()


func _render_breakthrough() -> void:
	var icon := get_theme_icon(&"matter", &"Singularity")
	var view := _game.ui_snapshot("x1", "singularity")
	var read_only := _mode == "breakthrough_milestones"
	_breakthrough_panel.refresh(_breakthrough_quote, view, read_only)
	var title := tr("singularity.milestones" if read_only else
		("feature.convergence" if _breakthrough_quote.is_final else "singularity.action"))
	_dialog.show_panel(title, icon, _error, _breakthrough_panel,
		"" if read_only else tr("singularity.action"), not read_only and _breakthrough_quote.ok)
	_layout_breakthrough.call_deferred()


func _layout_breakthrough() -> void:
	if _mode in ["breakthrough", "breakthrough_milestones"] and _dialog.visible:
		_dialog._layout()


func preview_phantom(quote: PhantomQuote) -> void:
	if is_open() or quote == null or not quote.ok:
		return
	if not _game.phantoms.warning_enabled():
		_game.phantoms.purchase(quote)
		return
	_phantom_quote = quote
	_open("phantom")
	_phantom_panel.warning.set_pressed_no_signal(false)
	_render_phantom()


func _render_phantom() -> void:
	_phantom_quote = _game.phantoms.preview_purchase(_phantom_quote.id)
	if _phantom_quote.before == null:
		_close()
		return
	_phantom_panel.refresh(_phantom_quote, _game.phantoms)
	_dialog.show_panel(tr("phantom." + _phantom_quote.id), PhantomScreen.ART[_phantom_quote.id], _error,
		_phantom_panel, tr("action.confirm"), _phantom_quote.ok)
	_layout_phantom.call_deferred()


func _layout_phantom() -> void:
	if _mode == "phantom" and _dialog.visible:
		_dialog._layout()


func preview_rebirth() -> void:
	if is_open() or _game.is_catching_up():
		return
	_open("rebirth")
	refresh()


func show_mastery(entry: Dictionary) -> void:
	if _mode == "rune_detail":
		_close()
	if is_open() or _game.is_catching_up():
		return
	var view := _game.mastery_detail(entry.id)
	if view.is_empty():
		return
	_entry = entry
	_open("mastery")
	_mastery.refresh(view, entry.color)
	_dialog.show_panel(tr("mastery.title") % UiParts.rune_name(entry), entry.icon, "", _mastery)


func preview_respec(quote: TalentQuote) -> void:
	if is_open() or quote == null or not quote.ok:
		return
	_respec_quote = quote
	_open("respec")
	_render_respec()


func choose_formation() -> void:
	if is_open() or _game.is_catching_up() or not _formation_available():
		return
	_open("formation")
	refresh()


func _formation_available() -> bool:
	return _game.ui_snapshot("x1", "awakening").awakening.ts >= _formation_gate


func refresh() -> void:
	if _busy:
		return
	match _mode:
		"phantom":
			_render_phantom()
		"ascension":
			_render_preview(ResetPreview.ascension(_game, _entry))
		"rebirth":
			_render_rebirth()
		"breakthrough", "breakthrough_milestones":
			_breakthrough_quote = _game.preview_breakthrough()
			_render_breakthrough()
		"respec":
			_respec_quote = _game.preview_talent("respec")
			_render_respec()
		"formation":
			if _formation_available():
				_render_selector()
			else:
				_close()
		"mastery":
			var view := _game.mastery_detail(_entry.id)
			if view.is_empty():
				_close()
			else:
				_mastery.refresh(view, _entry.color)
		"offline":
			_dialog.show_offline(OfflineReport.duration(_seconds),
				OfflineReport.rewards(_gain, _game.offline_energy, _game.offline_matter))


func _render_respec() -> void:
	var body := tr("talent.respec_hint") if _error.is_empty() else _error
	_dialog.show_details(tr("talent.respec"), body, TalentScreen.POINT, _respec_quote.ok)


func _render_rebirth() -> void:
	_rebirth_quote = _game.preview_rebirth()
	_requirements.refresh(_rebirth_quote, _game.ui_snapshot("x1", "rebirth").access.talent)
	var body := _error
	if body.is_empty() and (_rebirth_quote.requirements.is_empty() or
			_rebirth_quote.error_code == ProgressionResult.Code.NUMERIC_LIMIT):
		body = ResetPreview.error_text(_rebirth_quote)
	_dialog.show_panel(tr("layer.rebirth"), ResetPreview.REBIRTH_ICON, body, _requirements,
		tr("layer.rebirth"), _rebirth_quote.ok)
	_layout_rebirth.call_deferred()


func _layout_rebirth() -> void:
	if _mode == "rebirth" and _dialog.visible:
		_dialog._layout()


func _render_selector() -> void:
	_selector.refresh(_game.snapshot().awakening)
	_dialog.show_panel(tr("awakening.choose_form"), FormationScreen.FORMATION_ICON,
		tr("awakening.form_shop_hint") if _error.is_empty() else _error, _selector)


func _select_form(quote: AwakeningQuote) -> void:
	if _mode != "formation" or _busy or quote == null:
		return
	_busy = true
	var result := _game.confirm_awakening(quote)
	_busy = false
	if result.ok:
		_close()
	else:
		_error = ResetPreview.error_text(result)
		refresh()


func _render_preview(quote: Dictionary) -> void:
	_dialog.show_comparison(quote, _error, _busy)


func _confirm() -> void:
	if _busy or _dialog._confirm.disabled or _game.is_catching_up():
		return
	if _mode not in ["ascension", "rebirth", "breakthrough", "respec", "phantom"]:
		return
	_busy = true
	_dialog._confirm.disabled = true
	var result: ProgressionResult
	match _mode:
		"phantom":
			result = _game.phantoms.purchase(_phantom_quote, _phantom_panel.warning.button_pressed)
		"ascension":
			result = _game.ascend(_entry.id)
		"rebirth":
			result = _game.rebirth(_rebirth_quote)
		"breakthrough":
			result = _game.breakthrough(_breakthrough_quote)
		"respec":
			result = _game.confirm_talent(_respec_quote)
			if not result.ok:
				_respec_quote = _game.preview_talent("respec")
	_busy = false
	if not result.ok:
		_error = ResetPreview.error_text(result)
		if _mode == "breakthrough":
			_breakthrough_quote = _game.preview_breakthrough()
			_render_breakthrough()
		elif _mode == "respec":
			_render_respec()
		else:
			refresh()
	else:
		_close()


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
		if event.is_action_pressed(&"ui_cancel") and close_page.is_valid() and close_page.call():
			get_viewport().set_input_as_handled()
		return
	if _mode == "loading":
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		if _mode != "offline":
			_close()
	elif event.is_action_pressed(&"ui_accept") and get_viewport().gui_get_focus_owner() == null:
		var safe_action := _dialog._cancel
		if _mode == "offline":
			safe_action = _dialog._claim
		elif _mode in ["formation", "mastery", "rune_detail", "breakthrough_milestones"]:
			safe_action = _dialog._close
		safe_action.grab_focus()


func _notification(what: int) -> void:
	if what != NOTIFICATION_WM_GO_BACK_REQUEST:
		return
	if not is_open() and close_page.is_valid():
		close_page.call_deferred()
	elif is_open() and _mode not in ["loading", "offline"]:
		_close(false)
		_restore_back_behavior.call_deferred()


func _restore_back_behavior() -> void:
	if not is_open():
		get_tree().set_quit_on_go_back(_quit_on_back)


func _exit_tree() -> void:
	if is_open():
		get_tree().set_quit_on_go_back(_quit_on_back)
