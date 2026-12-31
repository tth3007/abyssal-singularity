extends MainShell

const PAGE := preload("res://scripts/features/qa/ui/qa_page.gd")
const SESSION := preload("res://scripts/core/qa/qa_session.gd")
const ICON := preload("res://assets/ui/qa/gm_tool_crystal.png")
var page: PAGE
var _badge: Label
var _quit_before := true
var _session: SESSION


static func shortcut(orbit: RuneOrbit, callback: Callable) -> void:
	var button := UiParts.button("")
	button.name = "GmEntry"
	button.accessibility_name = "GM"
	button.theme_type_variation = &"OrbitEffectChip"
	button.custom_minimum_size = Vector2(44, 44)
	orbit.add_child(button)
	button.pressed.connect(callback)
	var icon := UiParts.icon(ICON, 0)
	button.add_child(icon)
	icon.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	icon.offset_top = -2
	icon.offset_bottom = -9
	var caption := UiParts.label("GM", 10)
	caption.mouse_filter = MOUSE_FILTER_IGNORE
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.add_child(caption)
	caption.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	caption.offset_top = -16
	caption.offset_bottom = -2
	var mirror := func() -> void:
		var left := orbit._talent.get_rect()
		button.size = left.size
		button.position = Vector2(orbit.size.x - left.end.x, left.position.y)
	orbit.resized.connect(mirror)
	mirror.call()


func install(session: SESSION, leave: Callable) -> void:
	_session = session
	shortcut(_runes._orbit, show_page)
	page = PAGE.new()
	page.hide()
	_stack.add_child(page)
	_stack.move_child(page, _navigation.get_index())
	page.build(_runes.entries, request, leave)
	_badge = UiParts.label("", 13)
	_badge.name = "TestSave"
	_badge.mouse_filter = MOUSE_FILTER_IGNORE
	_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_badge.add_theme_color_override(&"font_color", Color("#ffc75c"))
	add_child(_badge)
	_badge.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	_dialog.modal_changed.connect(func(open: bool) -> void: _badge.visible = open or not page.visible)
	_refresh_safe_area()
	show_page()


func _apply_insets(insets: Vector4) -> void:
	if _badge != null:
		_badge.offset_left = insets.x
		_badge.offset_right = -insets.z
		_badge.offset_top = insets.y
		insets.y += 20.0
	super(insets)


func _release_pointer_focus() -> void:
	# Leave the on-screen keyboard attached after a tap in an editable field.
	if not get_viewport().gui_get_focus_owner() is LineEdit:
		super()


func show_page() -> void:
	if _dialog.is_open() or page.visible:
		return
	_quit_before = get_tree().is_quit_on_go_back()
	get_tree().set_quit_on_go_back(false)
	_stat_popover.dismiss(false)
	page.open(_session.snapshot(), _session.speed)
	page.show()
	_navigation_dirty = true
	_refresh()


func restore_back() -> void:
	if page.visible:
		get_tree().set_quit_on_go_back(_quit_before)
		page.hide()


func _open(section: String) -> void:
	if not _dialog.is_open() and ShellNavigation.is_available(section, _rebirth_unlocked, _awakening_unlocked):
		restore_back()
	super(section)


func _close_talent(refresh := true) -> bool:
	if page != null and page.visible and not _dialog.is_open():
		if not page.cancel_reset():
			_open("runes")
		return true
	return super(refresh)


func _refresh() -> void:
	super()
	if page == null:
		return
	_badge.text = tr("gm.badge") + "  ×%d" % _session.speed
	_badge.visible = not page.visible or _dialog.is_open()
	page.badge.text = _badge.text
	if page.visible:
		_runes.hide()
		_navigation.tabs[0].set_selected(false)


func request(field: String, value := "", id := "", rank := "") -> void:
	if not page.visible or _dialog.is_open():
		return
	var error := _session.command(field, value, id, rank)
	page.feedback(error)
	if not error.is_empty():
		return
	_notice = ""
	_refresh()
	if field == "scenario":
		_open("runes")
		if value in ["ts1-resonance", "ts3-formation", "ts6-refinement"]:
			_open("awakening")
			_awakening._subtabs._select(SESSION.FIXTURES.SCENARIOS.keys().find(value))
	elif field == "reset":
		page.open(_session.snapshot(), _session.speed)
		page.feedback("")
	elif field != "offline":
		page.sync(_session.snapshot(), _session.speed)
