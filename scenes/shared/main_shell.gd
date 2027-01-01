class_name MainShell
extends Control

var _game: GameManagerNode
var _catalog: Dictionary
var _section := "runes"
var _mode := "x1"
var _navigation_dirty := true
var _chapter_sync := false
var _singularity: SingularityScreen
var _notice := ""
var _banner: Label
var _header: ResourceHeader
var _stat_popover: StatPopover
var _preferences: PresentationPreferences
var _scroll: ScrollContainer
var _runes: RuneScreen
var _awakening: AwakeningScreen
var _shop: SoulShopScreen
var _talent: TalentScreen
var _quit_on_talent_back := true
var _settings: LanguageSettings
var _navigation: ShellNavigation
var _insets := Vector4.INF
var _dialog: SessionDialogs
var _stack: VBoxContainer
var _prior_focus: Control
@onready var _content: MarginContainer = %SafeContent

func _ready() -> void:
	%Background.color = Color("#10071b")
	var backdrop := UiParts.art(%Background, preload("res://assets/ui/backgrounds/rune_nebula_cover.tres"), 0.82)
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.self_modulate = Color("#bd77cd")
	resized.connect(_refresh_safe_area)
	_refresh_safe_area()
	if OS.has_feature("android"):
		get_viewport().set_meta(&"pointer_input", true)
		_enter_immersive_mode()
		var poll := Timer.new()
		poll.wait_time = 0.5
		poll.timeout.connect(_refresh_safe_area)
		add_child(poll)
		poll.start()

func _enter_immersive_mode() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	_refresh_safe_area.call_deferred()

func bind(game: GameManagerNode, catalog: Dictionary, visuals: Dictionary, preferences: PresentationPreferences) -> void:
	_game = game
	_catalog = catalog
	_preferences = preferences
	TranslationServer.set_locale(_preferences.locale())
	_stack = UiParts.stack(_content, 3)
	_banner = UiParts.wrapped("", 13, true)
	_stack.add_child(_banner)
	if not game.is_started():
		_banner.text = tr("status.start_failed")
		return
	_build_pages(visuals)
	_stat_popover = StatPopover.new()
	add_child(_stat_popover)
	_header.stat_requested.connect(_open_stat)
	_header.wallet_requested.connect(_open_wallet)
	_dialog = SessionDialogs.new()
	add_child(_dialog)
	_dialog.bind(game, _catalog)
	_runes._card.reparent(_dialog._dialog._extra, false)
	_runes.detail_requested.connect(func(entry: Dictionary) -> void: _dialog.show_rune_detail(entry, _runes._card))
	_dialog.close_page = _close_talent
	_dialog.modal_changed.connect(_modal_changed)
	var swipe := ScrollSwipeRouter.new()
	add_child(swipe)
	swipe.configure(_stack, [_header, _navigation, _banner], [_dialog._dialog._panel, _stat_popover._panel, _talent])
	_insets = Vector4.INF
	_refresh_safe_area()
	_game.state_changed.connect(_refresh)
	_game.offline_progress.connect(_offline_progress)
	_game.save_failed.connect(_save_failed)
	if _game.is_catching_up():
		_offline_progress(0.0)
	_refresh()
func _build_pages(visuals: Dictionary) -> void:
	_header = ResourceHeader.new()
	_header.name = "ResourceHeader"
	_stack.add_child(_header)
	_runes = RuneScreen.new()
	_runes.cycle_remainder = _game.cycle_presentation_remainder
	_runes.pair_definitions = _catalog.resonance_pairs
	_runes.pair_capacity = _catalog.max_resonance_links
	_runes.talent_gate = _catalog.talents.unlock_ts
	_runes.talent_requested.connect(_open_talent)
	_runes.settings_requested.connect(_open.bind("settings"))
	_runes.resonance_effect_requested.connect(_open_resonance_effect)
	for rune: Dictionary in _catalog.runes:
		_runes.entries.append(rune.merged(visuals[rune.id]))
	_runes.action_requested.connect(_rune_action)
	_runes.mastery_requested.connect(func(entry: Dictionary) -> void: _dialog.show_mastery(entry))
	_runes.mode_changed.connect(_set_mode)
	_runes.rebirth_requested.connect(func() -> void: _dialog.preview_rebirth())
	_stack.add_child(_runes)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.scroll_deadzone = 8
	_scroll.follow_focus = true
	_scroll.size_flags_vertical = SIZE_EXPAND_FILL
	_scroll.name = "PageScroll"
	_stack.add_child(_scroll)
	var pages := UiParts.stack(_scroll)
	pages.size_flags_horizontal = SIZE_EXPAND_FILL
	pages.size_flags_vertical = SIZE_EXPAND_FILL
	_shop = SoulShopScreen.new()
	_shop.configure(_game, _catalog.awakening, _runes.entries)
	_shop.purchase_requested.connect(_buy_soul)
	_awakening = AwakeningScreen.new()
	_awakening.configure(_game, _catalog, _runes.entries, _shop)
	_awakening.links_requested.connect(_set_resonance)
	_awakening.action_requested.connect(_confirm_awakening)
	_awakening.selector_requested.connect(func() -> void: _dialog.choose_formation())
	pages.add_child(_awakening)
	_awakening._subtabs.selection_changed.connect(_chapter_tab_changed)
	_talent = TalentScreen.new()
	_talent.configure(_game, _catalog.talents.nodes)
	_talent.hide()
	_content.add_child(_talent)
	_talent.closed.connect(func() -> void: _close_talent())
	_talent.purchase_requested.connect(_confirm_talent)
	_talent.respec_requested.connect(func(quote: TalentQuote) -> void: _dialog.preview_respec(quote))
	_shop.awakening_requested.connect(_confirm_awakening)
	_singularity = SingularityScreen.new()
	_singularity._game = _game
	_singularity.matter_purchase_requested.connect(func(quote: MatterPurchaseQuote) -> void:
		if not _dialog.is_open():
			_show_action_failure(_game.buy_matter_upgrade(quote))
			_refresh())
	_singularity.requested.connect(func() -> void: _dialog.preview_breakthrough())
	_singularity.phantom_purchase_requested.connect(func(quote: PhantomQuote) -> void: _dialog.preview_phantom(quote))
	_singularity.milestones_requested.connect(func() -> void: _dialog.preview_breakthrough(true))
	pages.add_child(_singularity)
	_singularity._tabs.selection_changed.connect(func(_index: int) -> void:
		_scroll.set_deferred("scroll_vertical", 0))
	_settings = LanguageSettings.new()
	_settings.language_selected.connect(_choose_language)
	_settings.motion_selected.connect(_set_reduced_motion)
	_settings.warning_selected.connect(func(enabled: bool) -> void: _show_action_failure(_game.phantoms.set_warning(enabled)))
	_settings.closed.connect(_open.bind("runes"))
	pages.add_child(_settings)
	_navigation = ShellNavigation.new()
	_stack.add_child(_navigation)
	_navigation.section_requested.connect(_open)

func _refresh() -> void:
	_mode = _game.phantoms.mode()
	if _talent.visible:
		var talent_view := _game.ui_snapshot(_mode, "talent")
		if talent_view.has("talent"):
			_talent.refresh(talent_view.talent, talent_view.active)
			_dialog.refresh()
			return
		if _dialog._mode == "respec":
			_dialog._close()
		_close_talent(false)
	var view := _game.ui_snapshot(_mode, "rebirth" if _section in ["awakening", "soul_shop"] else _section)
	if _navigation.update_access(view):
		_navigation_dirty = true
	if not _navigation.is_available(_section):
		_section = "runes"
		_navigation_dirty = true
		view = _game.ui_snapshot(_mode, _section)
	var rebirth_quote := ResetPreview.rebirth_snapshot(_game)
	_header.refresh(view, rebirth_quote)
	_stat_popover.refresh(_header.full_stat_values)
	_stat_popover.refresh_wallet(_header._full_wallet_values, _header._full_wallet_details)
	_banner.visible = not _game.is_catching_up() and (not _notice.is_empty() or not view.active)
	_banner.text = tr(_notice if not _notice.is_empty() else "status.unavailable")
	_runes.visible = _section == "runes"
	_scroll.visible = _section in ["awakening", "soul_shop", "settings", "singularity"]
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED if _section == "soul_shop" else ScrollContainer.SCROLL_MODE_AUTO
	_singularity.visible = _section == "singularity"
	_header.show()
	if _singularity.visible:
		_singularity.refresh(view, _game.preview_breakthrough())
	_awakening.visible = _section in ["awakening", "soul_shop"]
	_settings.visible = _section == "settings"
	if _runes.visible:
		_runes.refresh(view, _mode, rebirth_quote.ok and view.active)
	if _awakening.visible:
		_chapter_sync = true
		_awakening.refresh(view)
		_section = "soul_shop" if _awakening._subtabs.selected == 0 else "awakening"
		_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED if _section == "soul_shop" else ScrollContainer.SCROLL_MODE_AUTO
		_chapter_sync = false
	if _settings.visible:
		_settings.refresh(view.reduced_motion, view.active, _game.phantoms.warning_enabled(), _game.phantoms.available())
	if _navigation_dirty:
		_navigation.refresh(_section, view.reduced_motion)
		_navigation_dirty = false
	_dialog.refresh()

func _modal_changed(open: bool) -> void:
	if open:
		_stat_popover.dismiss(true)
		_prior_focus = get_viewport().gui_get_focus_owner()
	var focus_mode := FOCUS_BEHAVIOR_DISABLED if open else FOCUS_BEHAVIOR_INHERITED
	_stack.focus_behavior_recursive = focus_mode
	_talent.focus_behavior_recursive = focus_mode
	if not open and is_instance_valid(_prior_focus) and _prior_focus.is_visible_in_tree():
		UiParts.grab_navigation_focus(_prior_focus)

func _open_resonance_effect(anchor: Button, title: String, effect: String, color: Color) -> void:
	if not _dialog.is_open():
		_stat_popover.open_effect(anchor, title, effect, color)
func _open_stat(index: int) -> void:
	if not _dialog.is_open():
		_stat_popover.open(index, _header._stats[index], _header.full_stat_values)

func _open_wallet(index: int) -> void:
	if not _dialog.is_open():
		_header.open_wallet(index, _stat_popover)

func _rune_action(id: String, kind: String) -> void:
	if not _dialog.allows_rune_action(kind) or _game.is_catching_up():
		return
	match kind:
		"ascend":
			for entry: Dictionary in _catalog.runes:
				if entry.id == id:
					_dialog.preview_ascension(entry)
					return
		"unlock":
			if not _game.buy_rune(id).ok:
				_show_notice("status.unavailable")
		"buy":
			if not _game.buy_levels(id, _mode).ok:
				_show_notice("status.unavailable")

func _buy_soul(id: String) -> void:
	if _dialog.is_open() or _game.is_catching_up():
		return
	var result := _game.buy_soul_upgrade(id)
	if not result.ok:
		_notice = "status.save_failed" if result.error_code == ProgressionResult.Code.SAVE_FAILED 			else "status.unavailable"
		_refresh()
func _set_mode(mode: String) -> void:
	_mode = _game.phantoms.choose_mode(mode)
	_refresh()

func _open(section: String) -> void:
	if section == "rebirth":
		section = "soul_shop"
	if _dialog.is_open() or not _navigation.is_available(section):
		_navigation.refresh(_section)
		return
	_stat_popover.dismiss(false)
	_section = section
	if section in ["soul_shop", "awakening"]:
		_chapter_sync = true
		_awakening.open_section(_game.ui_snapshot(_mode, section), section)
		_chapter_sync = false
	_notice = ""
	_navigation_dirty = true
	_refresh()
	_scroll.set_deferred("scroll_vertical", 0)

func _chapter_tab_changed(index: int) -> void:
	_scroll.set_deferred("scroll_vertical", 0)
	if _chapter_sync or not _awakening.visible or _dialog.is_open():
		return
	_section = "soul_shop" if index == 0 else "awakening"
	_notice = ""
	_navigation_dirty = true
	_refresh()

func _confirm_awakening(quote: AwakeningQuote) -> void:
	if not _dialog.is_open() and quote != null:
		_notice = ""
		var result := _game.confirm_awakening(quote) if quote.ok else quote
		if not result.ok:
			_show_notice(ResetPreview.error_key(result))

func _open_talent() -> void:
	if _dialog.is_open() or _talent.visible:
		return
	var view := _game.ui_snapshot(_mode, "talent")
	if not view.active or not view.has("talent"):
		return
	_stat_popover.dismiss(false)
	_quit_on_talent_back = get_tree().is_quit_on_go_back()
	get_tree().set_quit_on_go_back(false)
	_stack.hide()
	_talent.show()
	_talent.reset_viewport()
	_talent.refresh(view.talent, view.active)
	UiParts.grab_navigation_focus(_talent._close)

func _close_talent(refresh := true) -> bool:
	if not _talent.visible or _dialog.is_open():
		return false
	_talent.hide()
	_stack.show()
	get_tree().set_quit_on_go_back(_quit_on_talent_back)
	if refresh:
		_refresh()
		UiParts.grab_navigation_focus(_runes._orbit._talent)
	return true

func _confirm_talent(quote: TalentQuote) -> void:
	if _talent.visible and not _dialog.is_open() and quote != null:
		var result := _game.confirm_talent(quote)
		_talent.show_error("" if result.ok else tr(ResetPreview.error_key(result)))

func _set_resonance(links: Array[String]) -> void:
	if not _dialog.is_open():
		_show_action_failure(_game.set_resonance(links))

func _set_reduced_motion(enabled: bool) -> void:
	if not _dialog.is_open():
		_show_action_failure(_game.set_reduced_motion(enabled))

func _show_action_failure(result: ProgressionResult) -> void:
	if not result.ok:
		_show_notice("status.save_failed" if result.error_code == ProgressionResult.Code.SAVE_FAILED
			else "status.unavailable")

func _choose_language(locale: String) -> void:
	if _preferences.save_locale(locale) != OK:
		_show_notice("status.save_failed")
		return
	_set_language(locale)

func _set_language(locale: String) -> void:
	TranslationServer.set_locale(locale)
	_navigation_dirty = true
	_refresh()

func _offline_progress(fraction: float) -> void:
	if _game.is_catching_up():
		if not _dialog.is_open() or fraction == 0.0:
			_settings._options.get_popup().hide()
		_dialog.show_loading(fraction)

func _save_failed(_code: int) -> void:
	_dialog.dismiss_loading()
	_show_notice("status.save_failed")

func _show_notice(message: String) -> void:
	_notice = message
	_refresh()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED and is_node_ready() and OS.has_feature("android"):
		_enter_immersive_mode()
	if what == NOTIFICATION_APPLICATION_RESUMED and is_node_ready():
		_refresh_safe_area()
		if _game != null and _game.is_started():
			_refresh_after_resume.call_deferred()

func _refresh_after_resume() -> void:
	if not _game.is_catching_up():
		_dialog.dismiss_loading()
	_refresh()

func _refresh_safe_area() -> void:
	_apply_insets(ShellSafeArea.android_insets(get_window(), size))

func _apply_insets(insets: Vector4) -> void:
	if _runes != null:
		var available := size.y - insets.y - insets.w
		_runes.set_compact(available < 650.0, available < 590.0)
		_navigation.set_compact(available < 590.0)
		_header.set_compact(available <= 540.0)
		_stack.add_theme_constant_override(&"separation", 1 if available <= 540.0 else 3)
	if _insets.is_equal_approx(insets):
		return
	_insets = insets
	var padding: int = get_theme_constant(&"spacing_8", &"ShellTokens")
	_content.add_theme_constant_override(&"margin_left", padding + ceili(insets.x))
	_content.add_theme_constant_override(&"margin_top", 6 + ceili(insets.y))
	_content.add_theme_constant_override(&"margin_right", padding + ceili(insets.z))
	_content.add_theme_constant_override(&"margin_bottom", padding + ceili(insets.w))
	if _dialog != null:
		_dialog.set_insets(insets)
	if _stat_popover != null:
		_stat_popover.set_insets(insets)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		get_viewport().set_meta(&"pointer_input", true)
		if not event.is_pressed():
			_release_pointer_focus.call_deferred()
	elif event is InputEventKey or event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.5):
		get_viewport().set_meta(&"pointer_input", false)

func _release_pointer_focus() -> void:
	var viewport := get_viewport()
	var owner := viewport.gui_get_focus_owner()
	if owner != null and viewport.get_meta(&"pointer_input", false):
		owner.release_focus()
