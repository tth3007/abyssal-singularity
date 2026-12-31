extends RefCounted

var _tree: SceneTree
var _shell: MainShell
var _game: GameManagerNode
var _failures := PackedStringArray()


func run(tree: SceneTree, directory: String) -> PackedStringArray:
	_tree = tree
	tree.root.size = Vector2i(360, 800)
	tree.root.content_scale_size = tree.root.size
	var catalog := ConfigService.new().load_catalog("res://data", true)
	var state := GameBootstrap.create_state(catalog)
	state.rebirth_count = 40
	state.awakening.ts = 9
	state.economy.essence = BigNumber.parse("1e285")
	for rune: RuneState in state.runes.values():
		rune.unlocked = true
		rune.ascension = 5
	state.runes.blood.mastery = BigNumber.parse("1280")
	var codec := SaveCodec.new(catalog, GameBootstrap.create_pricing(catalog))
	var file := FileAccess.open(directory.path_join(SaveService.MAIN), FileAccess.WRITE)
	file.store_string(codec.encode(state, int(Time.get_unix_time_from_system()) + 60, 0.125))
	file.close()
	if tree.change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene")) != OK:
		return ["Could not launch the main scene for AS-013."]
	await tree.scene_changed
	_game = tree.root.get_node("GameManager")
	_game.set_process(false)
	_shell = tree.current_scene.get_node("MainShell")
	_shell._set_language("vi")
	await _check_locked()
	await _tap(_shell._runes._orbit._core)
	await _tap(_shell._dialog._dialog._confirm)
	_check(_game.snapshot().awakening.ts == 10 and _shell._runes._card._mastery.is_visible_in_tree()
		and _shell._runes._orbit._talent_seal._state == SealOverlay.State.OPEN,
		"Rebirth immediately exposes the Talent page and Mastery indicator")
	await _capture("as013-talent-entry-vi")
	await _check_mastery(true)
	await _check_talent_transactions()
	await _check_portraits()
	return _failures


func _check_locked() -> void:
	var tabs := _shell._shop._tabs
	var indicator := _shell._runes._card._mastery
	_check(_shell._navigation.tabs.size() == 4 and tabs.buttons.size() == 3,
		"Four footer slots and exactly three Soul Hall tabs")
	_check(not indicator.is_visible_in_tree() and not _shell._dialog._mastery.is_visible_in_tree(),
		"TS9 completely hides the Mastery indicator and details")
	await _check_corner()
	var orbit := _shell._runes._orbit
	_check(_game.snapshot().rebirth_count == 40 and orbit._talent_seal._state == SealOverlay.State.SEALED,
		"TS9 seals Talent regardless of lifetime 40")
	await _tap(orbit._talent)
	var requirement := _shell._dialog._talent_requirement
	_check(requirement.is_visible_in_tree() and _shell.tr("awakening.unlock_cycle") % 10 in requirement.text
		and not _shell._talent.is_visible_in_tree() and _shell._navigation.is_visible_in_tree()
		and requirement.get_theme_color(&"font_color") == requirement.get_theme_color(&"danger", &"ShellTokens"),
		"TS9 click reveals only the current-cycle requirement in red")
	await _capture("as013-talent-locked-vi")
	await _tap(_shell._dialog._dialog._close)


func _check_corner() -> void:
	await _settle()
	var orbit := _shell._runes._orbit
	var area := orbit.get_global_rect()
	var icon := orbit._talent.get_global_rect()
	var opposite := Rect2(Vector2(area.end.x - 4 - icon.size.x, icon.position.y), icon.size)
	_check(area.encloses(icon) and icon.get_center().x < area.get_center().x
		and icon.get_center().y > area.get_center().y and icon.size.x >= 44 and icon.size.y >= 44
		and not icon.intersects(opposite) and not icon.intersects(orbit._core.get_global_rect()),
		"Talent is in the orbit's bottom-left, clear of the core and opposite corner")
	for rune: RuneTarget in orbit._buttons:
		var bounds := rune.get_global_rect()
		_check(not icon.intersects(bounds) and not opposite.intersects(bounds),
			"Orbit corner targets clear %s at %s" % [rune.name, bounds])


func _check_mastery(capture: bool) -> void:
	var card := _shell._runes._card
	var button := card._mastery
	var sheet := _shell._dialog._mastery
	_check(button.get_parent() == card._stat_row and button.size.x >= 44 and button.size.y >= 44
		and card.get_global_rect().encloses(button.get_global_rect())
		and card._title.size.x >= UiParts.text_width(card._title, card._title.get_theme_font_size(&"font_size")),
		"Mastery has a full touch target by level and Ascension, inside the Rune detail")
	await _tap(button)
	_check(sheet.is_visible_in_tree() and sheet._bonus.text.contains("+1%")
		and sheet._progress_text.text.contains("10K"), "Mastery uses highest earned tier and next progress")
	var panel := _shell._dialog._dialog._panel
	_check(panel.size.y <= 410 and panel.size.y >= 320
		and panel.get_global_rect().encloses(sheet._close.get_global_rect())
		and not _shell._dialog._dialog._scroll.get_v_scroll_bar().visible,
		"Mastery is compact and keeps its close controls in view")
	var expected := [
		[_shell.tr("mastery.milestone"), _shell.tr("mastery.bonus"), _shell.tr("mastery.status")],
		["100", "+1%", _shell.tr("mastery.state.reached")],
		["10K", "+3%", _shell.tr("mastery.state.next")],
		["1M", "+5%", _shell.tr("mastery.state.locked")],
	]
	for index: int in expected.size():
		for column: int in range(3):
			var cell := sheet._rows[index].get_child(column) as Label
			_check(cell.is_visible_in_tree() and cell.text == expected[index][column]
				and cell.size.x >= UiParts.text_width(cell, cell.get_theme_font_size(&"font_size"))
				and cell.size.y >= cell.get_theme_font(&"font").get_height(cell.get_theme_font_size(&"font_size"))
				and cell.get_theme_font_size(&"font_size") >= 12
				and panel.get_global_rect().encloses(cell.get_global_rect()),
				"Mastery cell %d,%d has readable and fully visible text" % [index, column])
	if capture:
		await _capture("as013-mastery-vi")
		await _tap(sheet._close)
	else:
		await _tap(_shell._dialog._dialog._close)
	_check(not _shell._dialog.is_open(), "The Mastery close action restores the Rune screen")


func _check_talent_transactions() -> void:
	var orbit := _shell._runes._orbit
	await _tap(orbit._buttons[1])
	var selected := _shell._runes._selected
	await _tap(orbit._talent)
	var talent := _shell._talent
	await _check_talent_layout(true)
	_check(not talent._purchase.disabled, "Root purchase offered")
	await _capture("as013-talent-vi")
	await _tap(talent._tree._buttons.thien_luat_vo_cuc)
	_check(talent._effect.text.contains("0,005") and talent._effect.text.contains("0,01"),
		"The longest capstone description uses real localized values")
	await _check_talent_layout(true)
	await _tap(talent._tree._buttons.huyet_no)
	_check(talent._purchase.disabled and talent._purchase.text.contains(_shell.tr("talent.node.khoi_nguyen")),
		"Selecting a locked node displays the missing prerequisite")
	await _tap(talent._tree._buttons.khoi_nguyen)
	await _tap(talent._purchase)
	await _tap(talent._tree._buttons.huyet_no)
	_check(not talent._purchase.disabled and talent._points.text.contains("2/3"),
		"Root purchase spends one point and exposes first branch nodes")
	await _tap(talent._purchase)
	await _tap(talent._respec)
	await _tap(_shell._dialog._dialog._confirm)
	_check(talent._points.text.contains("3/3") and talent._respec.disabled,
		"Respec via confirm clears the live build")
	await _tap(talent._close)
	_check(_shell._runes.is_visible_in_tree() and _shell._navigation.is_visible_in_tree()
		and _shell._runes._selected == selected, "Closing Talent restores the same Rune selection and normal footer")


func _check_talent_layout(expect_no_scroll: bool) -> void:
	await _settle()
	var talent := _shell._talent
	var nodes := talent._tree._buttons.values()
	_check(talent.is_visible_in_tree() and not _shell._navigation.is_visible_in_tree()
		and not _shell._header.is_visible_in_tree() and nodes.size() == 17
		and talent._heading.text == _shell.tr("nav.talent") and not talent._scroll.get_h_scroll_bar().visible,
		"Talent uses the separate, localized full-screen page")
	var area := talent.get_global_rect()
	_check(area.encloses(talent._close.get_global_rect()) and talent._close.size.x >= 44,
		"Talent close stays in the safe area")
	var orbit := talent._tree.get_global_rect()
	for index: int in nodes.size():
		var target: Rect2 = nodes[index].get_global_rect()
		_check(orbit.grow(0.1).encloses(target) and target.size.x >= 44 and target.size.y >= 44,
			"Talent node fits tree and has a readable touch area")
		for other: int in range(index):
			_check(not target.intersects(nodes[other].get_global_rect()), "Talent nodes have distinct touch areas")
	for badge: Label in talent._tree._badges.values():
		_check(badge.get_theme_font_size(&"font_size") >= 13 and not badge.text.is_empty()
			and badge.size.y >= 14, "Visible branch numbering has a dedicated readable cell")
	var viewport := talent._scroll.get_global_rect()
	if expect_no_scroll:
		_check(not talent._scroll.get_v_scroll_bar().visible and viewport.encloses(talent._purchase.get_global_rect())
			and viewport.encloses(talent._respec.get_global_rect()), "360×800 shows the tree, respec and purchase together")
	else:
		_check(talent._scroll.get_v_scroll_bar().visible, "Short safe area scrolls instead of clipping the tree")
		talent._scroll.ensure_control_visible(talent._purchase)
		await _settle()
		_check(viewport.grow(1).encloses(talent._purchase.get_global_rect())
			and area.encloses(talent._close.get_global_rect()), "Short portrait scroll reaches purchase and keeps X visible")


func _check_portraits() -> void:
	var orbit := _shell._runes._orbit
	await _tap(orbit._buttons[0])
	for locale: String in ["en", "vi"]:
		_shell._set_language(locale)
		for short: bool in [false, true]:
			_tree.root.size = Vector2i(320, 568) if short else Vector2i(360, 800)
			_tree.root.content_scale_size = _tree.root.size
			await _settle()
			_shell._apply_insets(Vector4(0, 16, 0, 20) if short else Vector4.ZERO)
			await _check_corner()
			await _check_mastery(false)
			await _tap(orbit._talent)
			await _check_talent_layout(not short)
			_shell._dialog.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
			await _settle()
			_check(not _shell._talent.is_visible_in_tree() and _shell._runes._selected == 0
				and _shell._navigation.is_visible_in_tree(), "System Back restores the original Rune")


func _settle() -> void:
	await _tree.process_frame
	await _tree.process_frame


func _tap(button: Button) -> void:
	var parent := button.get_parent()
	while parent != null:
		if parent is ScrollContainer:
			parent.ensure_control_visible(button)
		parent = parent.get_parent()
	await _tree.process_frame
	await _tree.process_frame
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = button.get_global_rect().get_center()
		_tree.root.push_input(event, true)
	await _tree.process_frame


func _capture(name: String) -> void:
	for flag: String in OS.get_cmdline_user_args():
		if flag.begins_with("--capture-as013-dir="):
			await RenderingServer.frame_post_draw
			var path := flag.trim_prefix("--capture-as013-dir=").path_join(name + ".png")
			_check(_tree.root.get_texture().get_image().save_png(path) == OK, "Write " + name)


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)
