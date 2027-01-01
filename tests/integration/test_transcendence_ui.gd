extends RefCounted

const FIXTURES := preload("res://scripts/core/qa/qa_fixtures.gd")

var _tree: SceneTree
var _shell: MainShell
var _game: GameManagerNode
var _failures := PackedStringArray()


func run(tree: SceneTree, directory: String) -> PackedStringArray:
	_tree = tree
	tree.root.size = Vector2i(360, 800)
	tree.root.content_scale_size = Vector2i(320, 568)
	var catalog := ConfigService.new().load_catalog("res://data", true)
	var state := FIXTURES.scenario(catalog, "ts9-boundary")
	state.rebirth_count = 40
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
	await _capture("as013-rebirth-ready-vi")
	await _tap(_shell._dialog._dialog._confirm)
	_check(_game.snapshot().awakening.ts == 10 and _shell._runes._card._mastery.visible
		and _shell._runes._orbit._talent_seal._state == SealOverlay.State.OPEN,
		"Rebirth immediately exposes the Talent page and Mastery indicator")
	await _check_overview_badges(catalog)
	await _capture("as013-talent-entry-vi")
	await _check_mastery(true)
	await _check_talent_transactions()
	await _check_portraits()
	return _failures


func _check_locked() -> void:
	var tabs := _shell._awakening._subtabs
	var indicator := _shell._runes._card._mastery
	_check(_shell._navigation.tabs.size() == 5 and tabs.buttons.size() == 4,
		"Five footer slots and exactly four Rebirth tabs")
	_check(not indicator.is_visible_in_tree() and not _shell._dialog._mastery.is_visible_in_tree(),
		"TS9 completely hides the Mastery indicator and details")
	await _check_corner()
	var orbit := _shell._runes._orbit
	_check(_game.snapshot().rebirth_count == 40 and orbit._talent_seal._state == SealOverlay.State.SEALED,
		"TS9 seals Talent regardless of lifetime 40")
	await _tap(orbit._talent)
	_check(orbit._talent.disabled and orbit._talent.accessibility_description.contains(
		_shell.tr("awakening.unlock_cycle") % 10) and not _shell._dialog.is_open()
		and not _shell._talent.is_visible_in_tree() and _shell._navigation.is_visible_in_tree(),
		"TS9 seals the entry without a popup and exposes the gate to accessibility.")
	await _capture("as013-talent-locked-vi")


func _check_overview_badges(catalog: ConfigCatalog) -> void:
	var fixture := FIXTURES.scenario(catalog, "ts10-transcendence")
	var ids := {"blood": "1280", "flame": "10000", "nature": "1000000", "light": "0", "void": "1000000"}
	for id: String in ids:
		fixture.runes[id].mastery = BigNumber.parse(ids[id])
	fixture.runes.light.mastery_lifetime = BigNumber.parse("1e309")
	fixture.runes.void.unlocked = false
	fixture.runes.void.ascension = 0
	_game._state.commit_progression(fixture)
	_game.state_changed.emit()
	var orbit := _shell._runes._orbit
	var tiers := {"blood": "cycles_100", "flame": "cycles_10k", "nature": "cycles_1m"}
	for index: int in orbit.entries.size():
		var id: String = orbit.entries[index].id
		if id not in ids:
			continue
		var badge := _shell._runes._rows[index]._laurel
		var texture: Texture2D = MasteryBadges.TEXTURES.get(tiers.get(id, ""))
		_check(badge.texture == texture and badge.visible == (texture != null), "Exact overview badge for " + id)
	var first := orbit._buttons[0]
	var first_row := _shell._runes._rows[0]
	_check(first._selected and first.find_children("*", "TextureRect", true, false).all(
		func(icon: TextureRect) -> bool: return icon.texture not in MasteryBadges.TEXTURES.values())
		and first_row._laurel.visible and first_row._laurel.size.y <= first_row._portrait.size.y * 0.6
		and first_row._laurel.get_global_rect().get_center().y > first_row._portrait.get_global_rect().get_center().y,
		"Orbit selection stays clean and the list laurel wraps the lower half of the portrait.")
	await _capture("as013-mastery-overview-vi")
	await _tap(orbit._buttons[orbit.entries.find_custom(func(entry: Dictionary) -> bool: return entry.id == "light")])
	_check(_shell._runes._card._mastery.visible and _shell._runes._card._mastery_icon.texture == MasteryBadges.NEUTRAL,
		"Zero cycle mastery at TS10 keeps the neutral target even with high lifetime mastery.")
	await _tap(_shell._runes._card._mastery)
	_check(_shell._dialog._mastery._bonus.text.contains("+0%"), "Neutral target opens the genuine zero-tier popup.")
	await _tap(_shell._dialog._dialog._close)
	await _tap(first)
	_check(_shell._runes._card._mastery_icon.texture == first_row._laurel.texture,
		"Rune title and list expose the same earned tier.")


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
	_check(orbit._talent.theme_type_variation == orbit._settings.theme_type_variation
		and orbit._talent.size == orbit._settings.size
		and orbit._talent_icon.size == (orbit._settings.get_child(0) as TextureRect).size,
		"Talent uses the exact Settings compact frame and icon footprint.")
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
	_check(sheet.is_visible_in_tree() and sheet._bonus.text.contains("+5%")
		and sheet._progress_text.text.contains("5K"), "Mastery uses highest earned tier and next progress")
	var panel := _shell._dialog._dialog._panel
	_check(panel.size.y <= 410 and panel.size.y >= 320
		and panel.get_global_rect().encloses(sheet._close.get_global_rect())
		and not _shell._dialog._dialog._scroll.get_v_scroll_bar().visible,
		"Mastery is compact and keeps its close controls in view")
	var expected := [
		[_shell.tr("mastery.milestone"), _shell.tr("mastery.bonus"), _shell.tr("mastery.status")],
		["500", "+5%", _shell.tr("mastery.state.reached")],
		["5K", "+10%", _shell.tr("mastery.state.next")],
		["50K", "+20%", _shell.tr("mastery.state.locked")],
	]
	for index: int in expected.size():
		if index > 0:
			var badge := sheet._rows[index].get_child(0) as TextureRect
			_check(badge.texture == MasteryBadges.TEXTURES.values()[index - 1], "Popup uses each exact tier art.")
		for column: int in range(3):
			var cell := sheet._rows[index].get_child(column + 1) as Label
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
	await _tap(_shell._dialog._dialog._close)
	var selected := _shell._runes._selected
	await _tap(orbit._talent)
	var talent := _shell._talent
	await _check_talent_layout(true)
	_check(not talent._purchase.disabled, "First branch node offered directly.")
	var total := 0
	for index: int in talent._trees.size():
		var branch: TalentTree = talent._trees[index]
		await _tap(branch._buttons[branch.first_id])
		total += branch._buttons.size()
		_check(talent._selected == branch.first_id and not talent._purchase.disabled,
			"Each branch's first node can be selected with an immediate valid quote.")
		await _check_talent_layout(true)
		await _capture(["as013-talent-vi", "as013-talent-time-vi", "as013-talent-soul-vi",
			"as013-talent-creation-vi"][index])
	_check(total == 16, "All four columns show exactly 16 nodes simultaneously.")
	await _tap(talent._trees[3]._buttons.thien_luat_vo_cuc)
	_check(talent._effect.text.contains("0,002") and talent._effect.text.contains("0,004"),
		"The longest capstone description uses real localized values")
	var destruction: TalentTree = talent._trees[0]
	await _tap(destruction._buttons.cuong_nang)
	_check(talent._purchase.disabled and talent._purchase.text.contains(_shell.tr("talent.node.huyet_no")),
		"Selecting a locked icon displays its missing sequential prerequisite.")
	await _tap(destruction._buttons.than_pha)
	_check(talent._effect.text.contains("Ấn đã Thăng Hoa"), "Thần Phá names its actual condition.")
	await _tap(destruction._buttons.huyet_no)
	await _tap(talent._purchase)
	await _tap(destruction._buttons.cuong_nang)
	_check(not talent._purchase.disabled and talent._points.text.contains("2/3"),
		"Buying a branch node spends one point and opens its successor.")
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
	var nodes: Array[Button] = []
	var font_size: int = talent._trees[0].heading.get_theme_font_size(&"font_size")
	var selected_count := 0
	var previous_right := 0.0
	var textures: Array[AtlasTexture] = []
	for branch: TalentTree in talent._trees:
		var bounds := branch.get_global_rect()
		_check(bounds.position.x >= previous_right and branch._buttons.size() == 4,
			"Four branches are parallel, each with four nodes.")
		previous_right = bounds.end.x
		_check(branch.heading.text == _shell.tr("talent.branch.short." + branch.branch)
			and branch.heading.accessibility_name == _shell.tr("talent.branch." + branch.branch)
			and branch.heading.get_theme_font_size(&"font_size") == font_size
			and branch.heading.size.x + 0.5 >= UiParts.text_width(branch.heading, font_size)
			and branch.heading.autowrap_mode == TextServer.AUTOWRAP_OFF,
			"Branch heading %s fits one line; font %d expected %d, width %.1f text %d" % [branch.heading.text, branch.heading.get_theme_font_size(&"font_size"), font_size, branch.heading.size.x, UiParts.text_width(branch.heading, font_size)])
		for id: String in branch._buttons:
			var button: Button = branch._buttons[id]
			var row: Dictionary = branch._rows[id]
			nodes.append(button)
			var target := button.get_global_rect()
			_check(bounds.grow(0.1).encloses(target) and target.size.x >= 44 and target.size.y >= 44
				and absf(target.get_center().x - bounds.get_center().x) < 1.0,
				"Node fits its column, is centered and has a full touch area.")
			_check(button.accessibility_name.contains(_shell.tr("talent.node." + id)),
				"Icon-only node retains accessible title.")
			var texture: AtlasTexture = row.portrait.texture
			_check(texture != null and texture not in textures, "Each node has distinct Cổ Ấn art.")
			textures.append(texture)
			_check(row.lock.visible == (id != branch.first_id
				and branch._nodes[id].prerequisite not in talent._view.owned),
				"Node lock reflects its real prerequisite.")
			if row.selection.visible:
				selected_count += 1
				_check(id == talent._selected and talent._icon.texture == texture,
					"Exactly the selected node has the gold ring and matching detail icon.")
	_check(talent.is_visible_in_tree() and not _shell._navigation.is_visible_in_tree()
		and not _shell._header.is_visible_in_tree() and nodes.size() == 16 and selected_count == 1
		and talent._heading.text == _shell.tr("nav.talent") and not talent._scroll.get_h_scroll_bar().visible,
		"Talent shows all 16 nodes in one separate localized page.")
	var area := talent.get_global_rect()
	_check(area.encloses(talent._close.get_global_rect()) and talent._close.size.x >= 44,
		"Talent close stays in the safe area")
	for index: int in nodes.size():
		for other: int in range(index):
			_check(not nodes[index].get_global_rect().intersects(nodes[other].get_global_rect()),
				"Talent nodes have distinct touch areas")
	var viewport := talent._scroll.get_global_rect()
	if expect_no_scroll:
		_check(not talent._scroll.get_v_scroll_bar().visible and viewport.encloses(talent._purchase.get_global_rect())
			and viewport.encloses(talent._respec.get_global_rect()), "360×800 shows the tree, respec and purchase together")
	else:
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
			_tree.root.content_scale_size = Vector2i(320, 568)
			await _settle()
			_shell._apply_insets(Vector4(0, 16, 0, 20) if short else Vector4.ZERO)
			await _check_corner()
			if _shell._dialog._mode != "rune_detail":
				await _tap(orbit._buttons[0])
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
