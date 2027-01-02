extends RefCounted

const SHELL := preload("res://scripts/features/qa/ui/qa_shell.gd")
const SESSION := preload("res://scripts/core/qa/qa_session.gd")
var _tree: SceneTree
var _gm: SHELL
var _failures := PackedStringArray()


func run(tree: SceneTree) -> PackedStringArray:
	_tree = tree
	_resize(Vector2i(360, 800))
	TranslationServer.set_locale("vi")
	if tree.change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene")) != OK:
		return ["Game scene unavailable"]
	await tree.scene_changed
	_gm = tree.current_scene.get_node_or_null("MainShell")
	if _gm == null:
		return ["Missing QA gameplay shell"]
	var original := _gm._game
	original.set_process(false)
	_check(original == tree.root.get_node("GameManager") and original._saves._root.ends_with("core_v2/qa")
		and not _gm.page.visible and not _gm._badge.is_visible_in_tree()
		and _gm._badge.text.ends_with("×1"), "launch straight to one QA gameplay shell")
	await _settle()
	_check_orbit(_gm)
	var positions := [_gm._header.get_rect(), _gm._runes.get_rect(), _gm._navigation.get_rect()]
	await _capture("entry")
	await _capture_font_fresh()
	await _tap(_gm.find_child("GmEntry", true, false))
	await _tap(_find("Return"))
	_check(positions == [_gm._header.get_rect(), _gm._runes.get_rect(), _gm._navigation.get_rect()],
		"same viewport and state keep header, body and footer geometry across GM")
	await _tap(_gm.find_child("GmEntry", true, false))
	if not _gm.page.visible:
		return ["GM tap did not open controls"]
	var shell := _gm
	var page := shell.page
	_check(shell._navigation.tabs.size() == 5 and page.visible, "QA preserves footer")
	_check(page.badge.is_visible_in_tree() and page.badge.text.contains("QA · V2"), "VI test indicator")
	for i: int in 3:
		await _tap(page.tabs.buttons[i])
		_check(page.tabs.selected == i, "select tab " + str(i))
		_check_layout()
		await _capture(["scenarios", "resources", "runes"][i])
	await _tap(page.runes._slots[1])
	var selected := page.runes._slots[1]
	var tile := selected.get_theme_stylebox(&"normal") as StyleBoxFlat
	_check(selected.button_pressed and tile.border_color == Color("#ffda44")
		and tile.corner_radius_top_left == 0, "GM selection has the square gold border.")
	await _capture("runes-selected")
	page.runes.level.text = "100"
	page.runes.rank.text = "2"
	await _tap(_find("Apply"))
	_check(_gm._game.snapshot().runes[page.runes._entries[1].id].level == 100, "Rune edit by tap")
	await _tap(_find("Offline300"))
	_check(shell._dialog.is_open() and _gm._game.is_catching_up(), "normal offline dialog")
	while _gm._game.is_catching_up():
		_gm._game._process(0.0)
	await _tap(shell._dialog._dialog._claim)
	await _tap(_find("Speed10"))
	_check(_gm._session.speed == 10 and shell._badge.text.ends_with("×10"), "visible test speed")
	await _tap(page.tabs.buttons[1])
	_check(page.fields.all(func(field: LineEdit) -> bool: return field.placeholder_text.is_empty()) and page.runes.level.placeholder_text.is_empty() and page.runes.rank.placeholder_text.is_empty(), "GM numeric placeholders are blank.")
	var blank_balance: Dictionary = _gm._game.snapshot().economy
	await _tap(_find("essence"))
	_check(_gm._game.snapshot().economy == blank_balance and page._message.text == tr("gm.invalid"), "Blank resource input is rejected without changing balance.")
	page.fields[0].text = "-1"
	await _tap(_find("essence"))
	_check(page._message.visible and page._message.text == tr("gm.invalid"), "visible rejection")
	page.fields[0].clear()
	await _tap(page.fields[0])
	_check(page.fields[0].has_focus(), "pointer release keeps text focus")
	for character: String in "1e150":
		var key := InputEventKey.new()
		key.pressed = true
		key.unicode = character.unicode_at(0)
		key.keycode = character.to_upper().unicode_at(0)
		_tree.root.push_input(key, true)
	_check(page.fields[0].text == "1e150", "typed scientific input")
	await _tap(_find("essence"))
	_check(_gm._game.snapshot().economy.essence.e == "150", "scientific input")
	await _tap(_find("Return"))
	_check(not page.visible and shell._game == original and original.snapshot().economy.essence.e == "150"
		and shell._badge.text.ends_with("×10"), "GM edit and speed survive closing controls")
	await _tap(shell.find_child("GmEntry", true, false))
	await _tap(page.tabs.buttons[0])
	await _tap(_find("ts1-resonance"))
	_check(shell._awakening.visible and shell._awakening._subtabs.selected == 1
		and shell._awakening._subtabs.is_locked(2), "TS1 direct, TS3 gate respected")
	await _tap(shell._navigation.tabs[0])
	await _tap(shell.find_child("GmEntry", true, false))
	await _tap(_find("ts3-formation"))
	_check(shell._awakening.visible and shell._awakening._subtabs.selected == 2
		and not shell._awakening._subtabs.is_locked(2), "direct Formation page")
	var parity := SESSION.FIXTURES.scenario(_gm._game._catalog, "ts3-formation")
	parity.awakening.revision = _gm._game.snapshot().awakening.revision
	_check(_gm._game.snapshot() == parity.snapshot(), "GUI matches CLI builder")
	await _tap(shell._navigation.tabs[0])
	_check_orbit(shell)
	await _capture("test-orbit")
	await _tap(shell.find_child("GmEntry", true, false))
	await _tap(_find("ts6-refinement"))
	var buy := shell._awakening._refinement._buy
	_check(buy.is_visible_in_tree() and not buy.disabled, "TS6 normal quote")
	await _tap(buy)
	_check(_gm._game.snapshot().awakening.ranks.values().has(1), "normal UI refinement transaction")
	await _tap(shell._navigation.tabs[0])
	await _tap(shell.find_child("GmEntry", true, false))
	await _tap(_find("ts9-boundary"))
	_check(shell._navigation.tabs[2].disabled, "TS9 cannot use lifetime Rebirths to enter Singularity")
	_check(not shell._runes._card._mastery.is_visible_in_tree() and _gm._game.preview_rebirth().ok, "TS9 boundary")
	await _tap(shell.find_child("GmEntry", true, false))
	await _tap(_find("ts10-transcendence"))
	await _tap(shell._runes._orbit._buttons[0])
	_check(shell._runes._card._mastery.is_visible_in_tree(), "Mastery shown in detail")
	await _tap(shell._dialog._dialog._close)
	await _tap(shell._runes._orbit._talent)
	_check(shell._talent.visible and not shell._badge.is_visible_in_tree(), "QA marker belongs only in Settings")
	await _tap(shell._talent._close)
	await _breakthrough()
	await _convergence()
	await preload("res://tests/integration/test_dark_hall_ui.gd").run(self, shell)
	await preload("res://tests/integration/test_phantom_ui.gd").run(self, shell)
	_resize(Vector2i(320, 568))
	await _settle()
	_check_orbit(shell)
	await _tap(shell.find_child("GmEntry", true, false))
	for locale: String in ["vi", "en"]:
		shell._set_language(locale)
		page.open(_gm._game.snapshot(), 1)
		for index: int in 3:
			await _tap(page.tabs.buttons[index])
			_check_layout()
		_check(page.badge.text.contains(tr("gm.badge")), "localized badge")
	await _tap(_find("Reset"))
	await _tap(_find("Cancel"))
	_check(_gm._game.snapshot().awakening.ts == 10, "cancel reset")
	await _tap(_find("Reset"))
	await _tap(_find("Confirm"))
	_check(_gm._game.snapshot().awakening.ts == 0 and _gm._session.speed == 1, "confirm reset")
	await _tap(_find("Return"))
	_check(not page.visible and shell.is_visible_in_tree() and shell._game == original
		and shell._badge.text.ends_with("×1"), "close GM restores same game at x1")
	_check_orbit(_gm)
	return _failures
func _check_card_inset(control: Control, horizontal: float, vertical: float, context: String) -> void:
	var parent := control.get_parent()
	while parent != null and not parent is PanelContainer:
		parent = parent.get_parent()
	if parent == null:
		_check(false, context + ": missing frame")
		return
	var frame := (parent as Control).get_global_rect()
	var inner := Rect2(frame.position + Vector2(horizontal, vertical),
		frame.size - Vector2(horizontal * 2.0, vertical * 2.0))
	_check(inner.grow(0.5).encloses(control.get_global_rect()), context + ": content stays inside padded frame")


func _check_inner_icon(icon: TextureRect, context: String) -> void:
	var crop := icon.texture as AtlasTexture
	_check(crop != null and crop.atlas != null and crop.region.position.x >= 24.0
		and crop.region.end.x <= 232.0 and icon.material is ShaderMaterial,
		context + ": original inner art, without baked square rim")


func _breakthrough() -> void:
	var shell := _gm
	var page := shell._singularity
	var tabs := shell._navigation.tabs
	var active := _gm._game
	await _tap(tabs[2])
	_check(page.is_visible_in_tree() and page._action.disabled and shell._header.visible and not shell._header.wallets[2].visible,
		"TS10 opens Singularity with shared header; Dark Matter remains hidden before first Breakthrough")
	_check(page._tabs.buttons.size() == 4 and page._tabs.buttons[1].disabled and page._tabs.buttons[2].disabled and page._tabs.buttons[3].disabled,
		"Purification and unimplemented Dark Hall/Echoes remain sealed before Breakthrough")
	await _tap(page._milestones_button)
	_check(shell._dialog._mode == "breakthrough_milestones" and not shell._dialog._dialog._confirm.visible
		and shell._dialog._breakthrough_panel._array._rows.size() == 7, "Locked breakthrough allows read-only milestone preview")
	await _tap(shell._dialog._dialog._close)
	await _tap(tabs[0])
	await _tap(shell.find_child("GmEntry", true, false))
	await _tap(shell.page.tabs.buttons[1])
	shell.page.fields[0].text = "1e64"
	await _tap(_find("essence"))
	await _tap(tabs[2])
	_check(shell._header.visible and page._heading.text == tr("layer.singularity") and page._panel._count_rule.label.text == "0/10"
		and page._action.theme_type_variation == &"CompactAction" and page._action.theme_type_variation == page._milestones_button.theme_type_variation
		and page._panel._reward.text.contains("+10") and page._panel._reward.get_theme_font_size("font_size") == 14 and not page._action.disabled, "Ready quote and compact rows")
	_check(page._panel._condition_rows.size() == 2
		and page._panel._condition_rows[0].status.text == "✓" and page._panel._condition_rows[1].status.text == "✓"
		and page._panel._summary.visible and page._panel._reset_summary.keep_title.text == "Giữ lại"
		and page._milestones_button.text == "Dị Điểm Đồ" and page._action.size.is_equal_approx(page._milestones_button.size), "Rebirth-style conditions, summary and equal actions")
	for row: Dictionary in page._panel._condition_rows:
		_check_card_inset(row.amount, 10, 8, "Breakthrough requirements")
	_check_card_inset(page._panel._reward, 10, 8, "Breakthrough reward")
	_check_inner_icon(page._panel._reward_icon, "Breakthrough reward")
	await _capture("as014-ready-vi")
	await _tap(page._action)
	var modal := shell._dialog._dialog
	_check(modal.visible and shell._dialog._breakthrough_panel._summary.visible
		and not shell._dialog._breakthrough_panel._requirements.visible and modal._confirm.visible
		and shell._dialog._breakthrough_panel._unlock_box.visible and not shell._dialog._breakthrough_panel._array.visible and shell.get_global_rect().encloses(modal._panel.get_global_rect()), "Confirmation with matching unlock and reset summary")
	await _capture("as014-confirm-vi")
	await _tap(modal._cancel)
	_check(_gm._game.snapshot().singularity.count == 0, "Cancel leaves wallet intact")
	_resize(Vector2i(320, 568))
	shell._set_language("en")
	await _settle()
	_check(page.size.x <= shell._scroll.size.x and page._action.text == "Breakthrough"
		and page._action.size.y >= 44, "Narrow English layout and action")
	await _tap(page._action)
	await _tap(modal._confirm, true)
	_check(not modal.visible and page.is_visible_in_tree() and shell._header._amounts[2].text == "10" and shell._header.wallets[2].visible
		and page._action.disabled and tabs[1].disabled and not tabs[2].disabled and tabs[3].disabled and tabs[4].disabled
		and not shell._badge.is_visible_in_tree(), "Reset relocks cycle features and keeps header clear")
	await preload("res://tests/integration/test_balance_ui.gd").after_breakthrough(self, shell)
	await preload("res://tests/integration/test_purification_ui.gd").run(self, page, shell, active)
	await _tap(shell._header.wallets[2])
	_check(shell._stat_popover._wallet_index == 2 and shell._stat_popover._wallet_rows.values[0].text == "9",
		"Shared Dark Matter wallet details after Breakthrough")
	await _tap(shell._stat_popover._close)
	await _tap(tabs[0])
	await _tap(shell._runes._orbit._settings)
	_check(shell._badge.is_visible_in_tree() and shell._badge.get_parent().get_global_rect().encloses(shell._badge.get_global_rect()), "QA marker is centered within Settings")
	await _capture("settings-badge-vi")
	await _tap(tabs[2])
	_check(page.is_visible_in_tree() and _gm._game == active, "Reopen in the same QA game")
	await _tap(tabs[0])
	await _tap(shell.find_child("GmEntry", true, false))
	await _tap(shell.page.tabs.buttons[0])
	await _tap(_find("ts10-transcendence"))


func _convergence() -> void:
	var shell := _gm
	var page := shell._singularity
	var modal := shell._dialog._dialog
	var active := _gm._game
	_resize(Vector2i(360, 800))
	shell._set_language("vi")
	await _settle()
	await _tap(shell.find_child("GmEntry", true, false))
	await _tap(shell.page.tabs.buttons[0])
	await _tap(_find("convergence-ready"))
	await _tap(shell._navigation.tabs[0])
	_check(shell._header.wallets[2].is_visible_in_tree()
		and not shell._header._secondary[2].visible
		and absf(shell._header.wallets[2].size.x - shell._header.wallets[1].size.x) <= 1.0,
		"Before Convergence, Dark Matter occupies the middle third without a passive rate")
	await _capture("as014a-wallet-before-vi")
	await _tap(shell._navigation.tabs[2])
	await _tap(page._milestones_button)
	var array := shell._dialog._breakthrough_panel._array
	_check(not page._tabs.buttons[2].disabled and not page._tabs.buttons[3].disabled, "Dark Hall and Phantoms open after their gates")
	_check(array.is_visible_in_tree() and array._rows.size() == 7
		and array._rows.back().status.text == tr("mastery.state.next"), "Milestone preview shows final gate")
	_check(page.size.x <= shell._scroll.size.x and shell._header.is_visible_in_tree(),
		"Milestone preview fits width and uses the shared resource header.")
	for row: Dictionary in array._rows:
		_check_card_inset(row.caption, 10, 8, "Milestone caption")
	_check_inner_icon(array._rows.back().art, "Final milestone")
	await _capture("as014a-array-vi")
	var header_rect := shell._header.get_global_rect()
	var footer_rect := shell._navigation.get_global_rect()
	modal._scroll.ensure_control_visible(array._rows.back().art)
	await _settle()
	_check(modal._scroll.get_global_rect().encloses(array._rows.back().art.get_global_rect())
		and shell._header.get_global_rect() == header_rect
		and shell._navigation.get_global_rect() == footer_rect,
		"Final milestone remains reachable in the modal; header and footer stay fixed.")
	await _capture("as014a-array-bottom-vi")
	await _tap(modal._close)
	await _tap(page._action)
	var panel := shell._dialog._breakthrough_panel
	_check(panel._gift.text.contains("+10") and panel._gift.visible and panel._unlock_box.visible
		and not panel._array.visible and panel._summary.visible and modal._confirm.visible and shell.get_global_rect().encloses(modal._panel.get_global_rect()),
		"Final compact confirmation includes the actual gift and unlock")
	await _capture("as014a-confirm-vi")
	await _tap(modal._cancel)
	_check(_gm._game.snapshot().singularity.secret_seals == "0", "Final cancel grants nothing")
	await _tap(page._action)
	await _tap(modal._confirm, true)
	_check(page._action.disabled and page._action.text == tr("status.converged")
		and page._eclipse.is_visible_in_tree() and shell._header._secondary[2].text.contains("0,5")
		and _gm._game.snapshot().singularity.secret_seals == "10" and page._eclipse.text.contains("Sắp ra mắt") and shell._navigation.tabs[3].disabled, "Real Convergence, rate and N7 coming soon")
	_check(shell._scroll.get_global_rect().encloses(page._eclipse.get_global_rect())
		and page._action.size.y >= 44, "Converged status and Eclipse fit portrait")
	_check(not page._panel._requirements.visible and page._panel._count_rule.label.text == "10/10"
		and page._panel._reset_summary.reset_labels.has("none") and page._panel._reset_summary._mode == "convergence", "Convergence no reset")
	_check_card_inset(page._panel._reward, 10, 8, "Convergence income")
	_check_card_inset(page._eclipse, 10, 8, "Convergence unlock")
	await _capture("as014a-converged-vi")
	await _tap(shell._navigation.tabs[0])
	var header := shell._header
	_check(header.wallets[2].is_visible_in_tree() and header._amounts[2].text == "42"
		and header._secondary[2].text.contains("0,5"),
		"Converged Dark Matter balance and passive rate are visible on Rune overview")
	_check_inner_icon(header._crystals[2], "Header Dark Matter")
	_check_inner_icon(shell._navigation.tabs[2]._image, "Singularity footer")
	await _capture("as014a-wallet-converged-vi")
	await _tap(header.wallets[2])
	_check(shell._stat_popover._wallet_index == 2 and shell._stat_popover._wallet_rows.values[0].text == header._full_wallet_values[2],
		"Dark Matter opens its own live wallet details")
	_check_inner_icon(shell._stat_popover._icon, "Dark Matter popup")
	await _capture("as014a-wallet-popup-vi")
	await _tap(shell._stat_popover._close)
	shell._set_language("en")
	await _settle()
	_check(header._secondary[2].text.contains("0.5"), "English passive rate uses the localized decimal.")
	await _tap(shell._navigation.tabs[0])
	await _tap(shell._navigation.tabs[2])
	_check(page._action.disabled and shell._header._secondary[2].text.contains("0.5")
		and page._eclipse.text.contains("10") and _gm._game == active,
		"English Convergence retains access, same game manager")
	await _capture("as014a-converged-en")
	await _tap(page._milestones_button)
	_check(array._rows.back().status.text == "✓" and not modal._confirm.visible, "Final milestone granted and still viewable after Convergence")
	await _capture("as014a-array-en")
	_resize(Vector2i(320, 568))
	await _settle()
	_check(page.size.x <= shell._scroll.size.x and page._tabs.buttons[1].size.y >= 44,
		"Narrow English milestones fit without horizontal scrolling")
	await _tap(modal._close)
	await _tap(shell._navigation.tabs[0])

func _capture_font_fresh() -> void:
	for locale: String in ["vi", "en"]:
		_gm._set_language(locale)
		for dims: Vector2i in [Vector2i(720, 1600), Vector2i(720, 1280)]:
			_resize(dims)
			await _settle()
			var row: RuneOverviewRow = _gm._runes._rows[0]
			_check(row.custom_minimum_size.y == 44 and row.action.size.y >= 44 and row.detail.size.y >= 44,
				"UI-FONT: fresh row and touch targets retain 44 px")
			_check(row._name.get_theme_font_size(&"font_size") == 10
				and _gm._runes._orbit_title.get_theme_font_size(&"font_size") <= 12
				and row.action.get_theme_font_size(&"font_size") <= 10, "UI-FONT: compact fresh typography")
			await _capture("font-fresh-%s-%s" % [dims.y, locale])
	_resize(Vector2i(360, 800))
	_gm._set_language("vi")
	await _settle()


func _resize(size: Vector2i) -> void:
	_tree.root.size = size
	_tree.root.content_scale_size = Vector2i(320, 568)


func _check_orbit(shell: MainShell) -> void:
	var orbit := shell._runes._orbit
	var button: Button = orbit.get_node("GmEntry")
	_check(button.accessibility_name == "GM" and button.text.is_empty()
		and button.get_child_count() == 1 and button.get_child(0) is TextureRect, "GM shortcut is icon only.")
	var rect := button.get_global_rect()
	var talent := orbit._talent.get_global_rect()
	_check(rect.size.x >= 44 and rect.size.y >= 44 and rect.size == talent.size
		and orbit.get_global_rect().encloses(rect), "corner target " + str(rect))
	for other: Control in orbit._buttons + [orbit._core, orbit._talent, orbit._settings, shell._runes._overview]:
		_check(not rect.intersects(other.get_global_rect()), "GM intersects " + other.name)
	_check(shell._navigation.get_global_rect().end.y <= shell.size.y, "footer fits")


func _check_layout() -> void:
	var page := _gm.page
	var bounds := page.get_global_rect()
	_check(bounds.end.x <= _gm.size.x and bounds.end.y <= _gm.size.y, "page fit " + str(bounds))
	var scroll: ScrollContainer = page._scrolls[page.tabs.selected]
	_check(scroll.get_child(0).size.x <= scroll.size.x, "no horizontal overflow " + str(page.tabs.selected))
	if page.tabs.selected == 1:
		for field: LineEdit in page.fields:
			_check(field.size.y == 44 and field.get_theme_stylebox(&"normal") is StyleBoxTexture,
				"Resource field uses the compact framed input with a 44px target.")
	for button: Button in page.find_children("*", "Button", true, false):
		if button.is_visible_in_tree():
			_check(button.size.x >= 44 and button.size.y >= 44, "button " + button.name + str(button.size))
	_check(_find("Return").get_global_rect().end.y <= _gm.size.y, "actions fit")


func _find(tag: String) -> Button:
	return _gm.page.find_child(tag, true, false)


func _tap(button: Control, across_tick := false) -> void:
	var parent := button.get_parent()
	while parent != null:
		if parent is ScrollContainer:
			parent.ensure_control_visible(button)
		parent = parent.get_parent()
	await _settle()
	_check(button.is_visible_in_tree(), "tap hidden " + button.name)
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = button.get_global_rect().get_center()
		_tree.root.push_input(event, true)
		if pressed and across_tick:
			_gm._game._process(0.25)
			await _tree.process_frame
	await _settle()


func _settle() -> void:
	for frame: int in 3:
		await _tree.process_frame


func _capture(tag: String) -> void:
	for flag: String in OS.get_cmdline_user_args():
		if flag.begins_with("--capture-gm-dir="):
			await RenderingServer.frame_post_draw
			var path := flag.trim_prefix("--capture-gm-dir=").path_join("gm-" + tag + ".png")
			_check(_tree.root.get_texture().get_image().save_png(path) == OK, "capture " + tag)


func _check(ok: bool, message: String) -> void:
	if not ok:
		_failures.append(message)
