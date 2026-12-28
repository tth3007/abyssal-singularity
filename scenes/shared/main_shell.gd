class_name MainShell
extends Control

var _game: GameManagerNode
const NAV_SECTIONS := ["runes", "resonance", "soul_shop", "settings"]
const NAV_ICONS: Array[Texture2D] = [
	preload("res://assets/ui/icons/nav_runes.svg"),
	preload("res://assets/ui/icons/resonance.png"),
	preload("res://assets/ui/icons/soul_shop.png"),
	preload("res://assets/ui/icons/nav_settings.svg"),
]

var _catalog: Dictionary
var _section := "runes"
var _mode := "x1"
var _navigation_dirty := true
var _notice := ""
var _title: Label
var _banner: Label
var _header: ResourceHeader
var _scroll: ScrollContainer
var _runes: RuneScreen
var _resonance: ResonanceScreen
var _shop: SoulShopScreen
var _settings: LanguageSettings
var _nav: Array[Button] = []
var _dialog: SessionDialogs
var _stack: VBoxContainer
var _prior_focus: Control
@onready var _content: MarginContainer = %SafeContent


func _ready() -> void:
	%Background.color = get_theme_color(&"background", &"ShellTokens")
	resized.connect(_refresh_safe_area)
	_refresh_safe_area()


func bind(game: GameManagerNode, catalog: Dictionary, visuals: Dictionary) -> void:
	_game = game
	_catalog = catalog
	_stack = UiParts.stack(_content, 4)
	_title = UiParts.label(tr("game.title"), 17)
	_title.theme_type_variation = &"ScreenTitle"
	_title.name = "Title"
	_stack.add_child(_title)
	_banner = UiParts.wrapped("", 13, true)
	_stack.add_child(_banner)
	if not game.is_started():
		_banner.text = tr("status.start_failed")
		return
	_build_pages(visuals)
	_dialog = SessionDialogs.new()
	add_child(_dialog)
	_dialog.bind(game, _catalog.rebirth_threshold)
	_dialog.modal_changed.connect(_modal_changed)
	_refresh_safe_area()
	_game.state_changed.connect(_refresh)
	_game.offline_progress.connect(_offline_progress)
	_game.save_failed.connect(_save_failed)
	_refresh()

func _build_pages(visuals: Dictionary) -> void:
	_header = ResourceHeader.new()
	_header.name = "ResourceHeader"
	_stack.add_child(_header)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.scroll_deadzone = 8
	_scroll.follow_focus = true
	_scroll.size_flags_vertical = SIZE_EXPAND_FILL
	_scroll.name = "PageScroll"
	_stack.add_child(_scroll)
	var pages := UiParts.stack(_scroll)
	pages.size_flags_horizontal = SIZE_EXPAND_FILL
	_runes = RuneScreen.new()
	_runes.mastery_milestones = _catalog.mastery_milestones
	for rune: Dictionary in _catalog.runes:
		_runes.entries.append(rune.merged(visuals[rune.id]))
	_runes.action_requested.connect(_rune_action)
	_runes.mode_changed.connect(_set_mode)
	_runes.rebirth_requested.connect(func() -> void: _dialog.preview_rebirth())
	pages.add_child(_runes)
	_resonance = ResonanceScreen.new()
	_resonance.configure(_catalog, _runes.entries)
	_resonance.links_requested.connect(_set_resonance)
	pages.add_child(_resonance)
	_shop = SoulShopScreen.new()
	_shop.purchase_requested.connect(_buy_soul)
	pages.add_child(_shop)
	_settings = LanguageSettings.new()
	_settings.language_selected.connect(_set_language)
	_settings.motion_selected.connect(_set_reduced_motion)
	pages.add_child(_settings)
	var nav := UiParts.row(_stack, 4)
	var group := ButtonGroup.new()
	for section: String in NAV_SECTIONS:
		var button := UiParts.button("")
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		button.toggle_mode = true
		button.button_group = group
		button.pressed.connect(_open.bind(section))
		button.icon = NAV_ICONS[_nav.size()]
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.add_theme_constant_override(&"icon_max_width", 28)
		nav.add_child(button)
		_nav.append(button)


func _refresh() -> void:
	var view := _game.ui_snapshot(_mode, _section)
	_nav[1].visible = view.rebirth_count > 0
	_title.text = tr("game.title")
	_header.refresh(view)
	_banner.visible = _game.is_catching_up() or not _notice.is_empty() or not view.active
	_banner.text = tr("offline.catching_up" if _game.is_catching_up() else (
		_notice if not _notice.is_empty() else "status.unavailable"
	))
	_runes.visible = _section == "runes"
	_resonance.visible = _section == "resonance"
	_shop.visible = _section == "soul_shop"
	_settings.visible = _section == "settings"
	if _runes.visible:
		_runes.refresh(view, _mode, _game.preview_rebirth().ok)
	if _resonance.visible:
		_resonance.refresh(view)
	if _shop.visible:
		_shop.refresh(view)
	if _settings.visible:
		_settings.refresh(view.reduced_motion, view.active)
	if _navigation_dirty:
		_refresh_navigation()
		_navigation_dirty = false
	_dialog.refresh()

func _refresh_navigation() -> void:
	for index: int in NAV_SECTIONS.size():
		_nav[index].tooltip_text = tr("nav." + NAV_SECTIONS[index])
		_nav[index].accessibility_name = _nav[index].tooltip_text
		_nav[index].set_pressed_no_signal(NAV_SECTIONS[index] == _section)


func _modal_changed(open: bool) -> void:
	if open:
		_prior_focus = get_viewport().gui_get_focus_owner()
	_stack.focus_behavior_recursive = FOCUS_BEHAVIOR_DISABLED if open else FOCUS_BEHAVIOR_INHERITED
	if not open and is_instance_valid(_prior_focus) and _prior_focus.is_visible_in_tree():
		_prior_focus.grab_focus()


func _rune_action(id: String, kind: String) -> void:
	if _dialog.is_open() or _game.is_catching_up():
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
	_mode = mode
	_refresh()


func _open(section: String) -> void:
	if _dialog.is_open() or (section == "resonance" and not _nav[1].visible):
		_refresh_navigation()
		return
	_section = section
	_notice = ""
	_navigation_dirty = true
	_refresh()
	_scroll.set_deferred("scroll_vertical", 0)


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


func _set_language(locale: String) -> void:
	TranslationServer.set_locale(locale)
	_navigation_dirty = true
	_refresh()


func _offline_progress(fraction: float) -> void:
	_refresh()
	if _game.is_catching_up():
		_banner.text = tr("offline.progress_format") % int(fraction * 100)

func _save_failed(_code: int) -> void:
	_show_notice("status.save_failed")

func _show_notice(message: String) -> void:
	_notice = message
	_refresh()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED and is_node_ready():
		_refresh_safe_area()
		if _game != null and _game.is_started():
			_refresh.call_deferred()


func _refresh_safe_area() -> void:
	var padding: int = get_theme_constant(&"spacing_8", &"ShellTokens")
	var insets := Vector4.ZERO
	if OS.has_feature("android") and get_window().size.x > 0 and get_window().size.y > 0:
		var window_pixels := Rect2i(get_window().position, get_window().size)
		var safe_pixels := DisplayServer.get_display_safe_area().intersection(window_pixels)
		if safe_pixels.has_area():
			var scale_to_ui := size / Vector2(window_pixels.size)
			var start := Vector2(safe_pixels.position - window_pixels.position) * scale_to_ui
			var end := Vector2(window_pixels.end - safe_pixels.end) * scale_to_ui
			insets = Vector4(start.x, start.y, end.x, end.y)
	_content.add_theme_constant_override(&"margin_left", padding + ceili(insets.x))
	_content.add_theme_constant_override(&"margin_top", 4 + ceili(insets.y))
	_content.add_theme_constant_override(&"margin_right", padding + ceili(insets.z))
	_content.add_theme_constant_override(&"margin_bottom", padding + ceili(insets.w))
	if _dialog != null:
		_dialog.set_insets(insets)
