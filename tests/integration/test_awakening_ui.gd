extends RefCounted

const MAIN := "application/run/main_scene"
const SUBTAB_TEST = preload("res://tests/integration/test_progression_subtabs.gd")

var _tree: SceneTree
var _shell: MainShell
var _game: GameManagerNode
var _dialog: PresentationDialog
var _screen: AwakeningScreen
var _failures := PackedStringArray()


func run(tree: SceneTree, directory: String) -> PackedStringArray:
	_tree = tree
	tree.root.size = Vector2i(360, 800)
	tree.root.content_scale_size = Vector2i(320, 568)
	TranslationServer.set_locale("vi")
	if tree.change_scene_to_file(ProjectSettings.get_setting(MAIN)) != OK:
		return ["AS-012B could not launch the configured scene."]
	await tree.scene_changed
	_game = tree.root.get_node("GameManager") as GameManagerNode
	_game.set_process(false)
	_shell = tree.current_scene.get_node("MainShell") as MainShell
	_screen = _shell._awakening
	_dialog = _shell._dialog._dialog
	if not _game.is_started() or _screen == null:
		return ["AS-012B could not start the actual UI."]
	var subtabs := SUBTAB_TEST.new()
	subtabs.bind(self, tree, _shell, _game)
	await _navigation_layout(false)
	await _rebirth(directory, subtabs)
	await subtabs.check_locked_tabs()
	await _resonance()
	await _formation(subtabs)
	await _refinement(subtabs)
	await subtabs.check_later_gates()
	await _navigation_layout(true)
	await subtabs.check_relock_after_refresh()
	return _failures


func _navigation_layout(unlocked: bool) -> void:
	var navigation := _shell._navigation
	var original_size := _tree.root.size
	var original_language := TranslationServer.get_locale()
	for width: int in [360, 320]:
		_tree.root.size = Vector2i(width, 800 if width == 360 else 568)
		_tree.root.content_scale_size = Vector2i(320, 568)
		for locale: String in ["vi", "en"]:
			_shell._set_language(locale)
			await _check_footer_tabs(navigation, unlocked)
			if unlocked:
				await _tap(navigation.tabs[1])
				await _tap(_screen._tabs[0])
				await _tree.process_frame
				_check_ornaments()
				await _tap(_screen._tabs[1])
				_check_formation_header()
	_tree.root.size = original_size
	_tree.root.content_scale_size = Vector2i(320, 568)
	_shell._set_language(original_language)
	await _tap(navigation.tabs[0])


func _check_footer_tabs(navigation: ShellNavigation, unlocked: bool) -> void:
	_check(navigation.tabs.size() == 5, "Five chapter navigation slots; settings is a separate shortcut.")
	var awakening := navigation.tabs[1] as FooterTab
	_check(awakening._image.texture is AtlasTexture
		and AwakeningScreen.ICON == (awakening._image.texture as AtlasTexture).atlas
		and awakening._image.material is ShaderMaterial,
		"Tái Sinh uses the same standalone icon in the footer and heading.")
	for index: int in navigation.tabs.size():
		var tab := navigation.tabs[index] as FooterTab
		var locked := index >= 2 or (not unlocked and index == 1)
		_check(tab.disabled == locked and (tab._seal._state == SealOverlay.State.SEALED) == locked
			and tab.accessibility_name == _shell.tr("nav." + ShellNavigation.SECTIONS[index]),
			"Footer artwork, seal, and localized names coexist with the correct lock state.")
		var prior := _shell._section
		await _tap(tab)
		var expected: String = prior if locked else ("soul_shop" if index == 1 else ShellNavigation.SECTIONS[index])
		_check(_shell._section == expected and tab.button_pressed == not locked,
			"Real footer input selects only an available section.")
		if not locked:
			_check_corners(navigation, tab)


func _check_corners(navigation: ShellNavigation, tab: FooterTab) -> void:
	var bounds := Rect2(Vector2.ZERO, tab.size)
	for side: Side in [SIDE_LEFT, SIDE_RIGHT]:
		var top := tab.selected_corner_rect(side, SIDE_TOP)
		var bottom := tab.selected_corner_rect(side, SIDE_BOTTOM)
		_check(bounds.encloses(top) and bounds.encloses(bottom) and top.end.y < bottom.position.y
			and is_equal_approx(top.position.y, 0.0) and is_equal_approx(bottom.end.y, bounds.end.y),
			"All four selected corner patches fit and align vertically to the rail.")
		if tab.rail_edge == -1 and side == SIDE_LEFT:
			_check(is_equal_approx(tab.position.x + top.position.x, 0.0), "Outer left corners align to the rail edge.")
		elif tab.rail_edge == 1 and side == SIDE_RIGHT:
			_check(is_equal_approx(tab.position.x + top.end.x, navigation.size.x), "Outer right corners align to the rail edge.")


func _check_ornaments() -> void:
	var page := _screen._resonance
	var badge := page._count.get_parent() as PanelContainer
	var links := badge.get_parent() as OrnamentalTextSeparator
	var note := page._note.get_parent() as OrnamentalTextSeparator
	var live_count: int = _game.snapshot().resonance_links.size()
	_check(page._count.text == _shell.tr("resonance.slots") % [live_count, page._capacity]
		and is_equal_approx(badge.size.y, 24.0) and not note.framed,
		"Localized live count fits its compact badge and the Soul Hall hint is unframed.")
	for separator: OrnamentalTextSeparator in [links, note]:
		var left := separator.get_child(0) as Control
		var right := separator.get_child(2) as Control
		_check(absf(left.size.x - right.size.x) <= 1.0 and left.size.x > 17.0,
			"Ornaments around %s have symmetric room (%s px and %s px)." % [separator.label.text, left.size.x, right.size.x])


func _check_formation_header() -> void:
	var page := _screen._formation
	var selected: String = _game.snapshot().awakening.selected
	var row := page._selector.get_parent() as HBoxContainer
	var icon := row.get_child(0) as TextureRect
	var face := page._selector.get_theme_stylebox(&"normal") as StyleBoxTexture
	_check(icon.texture == FormationScreen.FORMATION_ICON and page._form_name.text == AwakeningDisplay.form_name(selected)
		and page._selector.text == _shell.tr("awakening.change_formation")
		and icon.texture.resource_path == "res://assets/ui/icons/formation_scroll.png"
		and page._selector.icon == null and page._selector.alignment == HORIZONTAL_ALIGNMENT_CENTER
		and page._selector.theme_type_variation == &"RuneBuyMode"
		and page._selector.size.x >= 56.0 and is_equal_approx(page._selector.size.y, 44.0)
		and face != null and is_equal_approx(page._selector.size.y + face.expand_margin_top + face.expand_margin_bottom, 26.0)
		and row.get_global_rect().encloses(page._selector.get_global_rect())
		and absf(row.get_global_rect().get_center().x - (row.get_parent() as Control).get_global_rect().get_center().x) <= 1.0,
		"The centered formation selector uses the approved scroll, a 56x44 minimum target and the existing 26px mode face.")
	_check(page._effects_title.text == _shell.tr("awakening.effects")
		and page._effects_title.global_position.y > page._status.get_global_rect().end.y,
		"The localized Effects panel follows the formation grid and matching progress.")


func _rebirth(directory: String, visual_checks: RefCounted) -> void:
	var core := _shell._runes._orbit._core
	await _tap(core)
	var requirements := _shell._dialog._requirements
	_check(_shell._dialog._mode == "rebirth" and requirements._rows.size() == 3
		and requirements._rows.all(func(row: Dictionary) -> bool: return row.status.text == "×") and _dialog._confirm.disabled,
		"Fresh core opens all three live requirements with a disabled reset button.")
	await _capture("rebirth-requirements")
	_check(requirements._milestone_rows.map(func(row: Dictionary) -> int: return row.ts) == [1, 2, 3, 4, 5, 6, 7, 8, 10],
		"Milestones list only actual feature gates.")
	_check(requirements._milestone_rows.all(func(row: Dictionary) -> bool: return row.number.text == str(row.ts))
		and requirements._reset_summary.reset_title.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER,
		"Milestone numbers omit TS and reset column heading is centered.")
	await _tap(_dialog._close)
	await visual_checks.check_rebirth_core()
	await _tap(core)
	var quote := _game.preview_rebirth()
	_check(_shell._dialog._mode == "rebirth" and quote.ok and not _dialog._offline_rewards.visible,
		"At the exact threshold the core opens the same milestone modal with a single reward.")
	_game._state.economy.essence = BigNumber.parse("1e13")
	await _tap(_dialog._confirm)
	_check(_dialog._body.text == _shell.tr("awakening.stale_quote") and _game.snapshot().rebirth_count == 0,
		"A stale displayed quote cannot execute, and exposes the refreshed quote.")
	_check(requirements._reward.text == "+4 " + _shell.tr("currency.soul_shards"), "Updated comparison shows the new reward band.")
	_check(_game.save_game() == SaveResult.Code.SAVED, "Fresh real entry writes the staged v2 fixture.")
	var path := directory.path_join(SaveService.MAIN)
	var original := FileAccess.get_file_as_string(path)
	_check(int(JSON.parse_string(original).schema_version) == SaveCodec.SCHEMA_VERSION, "Fresh save uses current schema.")
	var external := directory.path_join(SaveService.TEMP)
	var file := FileAccess.open(external, FileAccess.WRITE)
	file.store_string("external")
	file.close()
	var before := _game.snapshot()
	await _tap(_dialog._confirm)
	_check(_game.snapshot() == before and FileAccess.get_file_as_string(path) == original
		and _dialog._body.text == _shell.tr("status.save_failed"), "A failed UI reset rolls back state and rewards.")
	DirAccess.remove_absolute(external)
	await _tap(_dialog._confirm)
	_dialog.confirmed.emit()
	var view := _game.snapshot()
	_check(not _dialog.visible and view.awakening.ts == 1 and view.rebirth_count == 1
		and view.runes.blood.level == 1 and view.economy.soul_shards == BigNumber.parse("4").serialize(),
		"Retry resets Blood to level 1 and commits the quote once.")
	visual_checks.check_core_cleared()
	_check(FileAccess.get_file_as_string(directory.path_join(SaveService.BACKUP)) == original,
		"Successful retry rotates the original v2 save exactly once.")


func _resonance() -> void:
	await _tap(_shell._navigation.tabs[1])
	await _tap(_shell._awakening._tabs[0])
	var rows := _screen._resonance._rows
	_check(rows.light_nature.get_index() == rows.blood_flame.get_index() + 1,
		"Quang–Mộc immediately follows Huyết–Viêm in the visual row order.")
	_check(rows.blood_flame.action.disabled and rows.frost_storm.action.disabled,
		"One sealed Rune and an unowned pair disable the respective actions.")
	_open_runes()
	await _tap(rows.blood_flame.action)
	_check(_game.snapshot().resonance_links == ["blood_flame"]
		and _game.snapshot().awakening.legacy_pairs.is_empty(), "Fresh V2 grants no imported links.")
	_check(rows.blood_flame._was_active and rows.frost_storm.action.disabled,
		"A default open pair activates and unpaid pairs stay gated.")
	for pair_row: ResonancePairRow in rows.values():
		_check(pair_row.size.y == 56.0, "Resonance row %s is %s px instead of 56." % [pair_row.name, pair_row.size.y])
		var padded := pair_row.get_global_rect().grow_individual(-8, -6, -8, -6)
		for label: Label in [pair_row._names, pair_row._effect, pair_row._status]:
			_check(padded.grow(0.5).encloses(label.get_global_rect()) and label.size.y + 0.5 >= label.get_combined_minimum_size().y,
				"Resonance label fits inside padded row: %s" % label.text)
		_check(pair_row._names.get_global_rect().end.y <= pair_row._effect.global_position.y + 0.5
			and pair_row._effect.get_global_rect().end.y <= pair_row._status.global_position.y + 0.5, "Resonance labels do not overlap.")
		_check(pair_row.action.size.y >= 44 and padded.grow(0.5).encloses(pair_row.action.get_global_rect()), "44px action fits frame.")
	_game._state.runes.frost.unlocked = false
	_game.state_changed.emit()
	await _tree.create_timer(0.36).timeout
	for seal: SealOverlay in rows.blood_flame._seals:
		_check(seal._state == SealOverlay.State.OPEN and seal._break_progress >= 1.0,
			"Both portraits of an active pair finish clearing their seals.")
	_check(rows.frost_storm._seals[0]._state == SealOverlay.State.SEALED
		and rows.frost_storm._seals[1]._state == SealOverlay.State.OPEN,
		"Only the actually locked member keeps its seal.")
	await _capture("awakening-resonance")
	_checkpoint(2)
	_check(_screen._subtabs.is_locked(2), "TS2 still seals Formation.")
	_open_runes()
	await _tap(_shell._navigation.tabs[1])

	await _capture("soul-shop-basic")

	var price := _shell._shop.find_child("Buy_frost_storm", true, false) as Button
	_check(not price.disabled and price.text == "2", "Soul Hall shows the real pair price at TS2.")
	_shell._shop._scroll.ensure_control_visible(price)
	await _tree.process_frame
	await _capture("soul-shop-resonance")
	var balance := _game._state.economy.soul_shards
	await _tap(price)
	await _tap(price)
	_check(_game.snapshot().awakening.purchased_pairs == ["frost_storm"] and not _dialog.visible
		and _game._state.economy.soul_shards.compare(balance.sub(BigNumber.parse("2"))) == 0,
		"Pair permission purchase commits once and opens no dialog.")
	await _tap(_shell._navigation.tabs[1])
	await _tap(_shell._awakening._tabs[0])
	await _tap(rows.frost_storm.action)
	_check(rows.frost_storm._was_active, "Owned pair can activate only after its two Runes open.")


func _formation(subtabs: RefCounted) -> void:
	_checkpoint(3)
	await _tap(_screen._tabs[1])
	var page := _screen._formation
	_check(not _screen._subtabs.is_locked(2) and _screen._subtabs._captions[2].theme_type_variation != &"MutedLabel"
		and page._selector.is_visible_in_tree(),
		"Formation grid and chooser become available at TS3.")
	await subtabs.check_partial_formation()
	await _tap(page._selector)
	var selector := _shell._dialog._selector
	_check(selector._rows.size() == 3 and selector._rows.tu_linh.button.disabled
		and selector._rows.luan_chuyen.button.disabled and selector._rows.ngung_hon.button.disabled,
		"At TS3 the default form is already selected and paid forms remain gated.")
	await _tap(_dialog._close)
	await subtabs.check_formation_prices()
	await _tap(_shell._navigation.tabs[1])
	await _tap(_shell._awakening._tabs[1])
	await _tap(page._selector)
	var form_textures := {}
	for id: String in selector._rows:
		var item: Dictionary = selector._rows[id]
		var button := item.button as Button
		var texture := (button.get_child(0).get_child(0) as TextureRect).texture
		form_textures[texture.resource_path] = true
		_check(texture.resource_path.ends_with("/formation_%s.png" % id), "Each chooser row uses its dedicated borderless formation artwork.")
		_check(is_equal_approx(button.size.y, AwakeningDisplay.ROW_HEIGHT)
			and button.theme_type_variation == &"CompactAction",
			"All three formation chooser items use the same 56px height and compact frame.")
	_check(form_textures.size() == 3, "Formation icons are distinct.")
	await _capture("awakening-formation-selector")
	_check(not selector._rows.luan_chuyen.button.disabled and selector._rows.ngung_hon.button.disabled,
		"Selector exposes purchased forms and keeps gated forms disabled.")
	await _tap(selector._rows.luan_chuyen.button)
	_check(not _dialog.visible and _game.snapshot().awakening.selected == "luan_chuyen",
		"Selecting the actual purchased form saves its stable ID.")
	var first: String = _game.snapshot().awakening.slots[0]
	var second: String = _game.snapshot().awakening.slots[1]
	await _tap(page._slots[0])
	await _tap(page._slots[1])
	var swapped: Array = _game.snapshot().awakening.slots
	_check(swapped[0] == second and swapped[1] == first, "Two touches swap exactly two slots.")
	_check(page._effects_frame.get_children().all(func(child: Node) -> bool: return not child is SealOverlay)
		and page._effects_frame.accessibility_name.ends_with("(%s)" % _shell.tr("awakening.formation_inactive"))
		and page._bonus.text == AwakeningDisplay.form_bonus(_game.ui_catalog().awakening.forms.luan_chuyen) + " (%s)" % _shell.tr("awakening.formation_inactive")
		and page._bonus.modulate == page._bonus.get_theme_color(&"font_color", &"MutedLabel"),
		"An unmatched formation shows the correct gray bonus with an inline localized inactive label and no seal.")
	var target: Array = _game._catalog.awakening.forms.luan_chuyen.slots
	_check(page._slots.size() == 10 and page._slots.all(func(slot: AwakeningRuneSlot) -> bool:
		return slot._icon.size.x >= 46.0 and slot.size.x >= 48.0 and slot.size.y >= 63.0),
		"The 2×5 formation retains its touch targets and larger portraits at 360px.")
	for index: int in target.size():
		var slot := page._slots[index]
		var expected := slot._matched if swapped[index] == target[index] and _game.snapshot().runes[swapped[index]].unlocked else slot._neutral
		_check(slot.get_theme_stylebox(&"normal") == expected, "Formation uses the border for the actual slot match.")
	await _tap(page._slots[0])
	_check(page._slots[0].get_theme_stylebox(&"normal") == page._slots[0]._selected,
		"A selected formation slot uses its own frame.")
	await _capture("awakening-formation")
	await _tap(page._slots[0])
	_check(page._first == -1 and _game.snapshot().awakening.slots == swapped,
		"Touching the selected slot again clears selection without swapping.")
	for index: int in target.size():
		var other: int = _game.snapshot().awakening.slots.find(target[index])
		if index != other:
			await _tap(page._slots[index])
			await _tap(page._slots[other])
	_check(page._link_states.count(1) == 8, "Correct open adjacent slots connect horizontally.")
	_check(_game.ui_snapshot("x1", "awakening").formation_active and page._status.text.begins_with("10/10"),
		"Only the exact ten slots activate the chosen form.")
	_check(page._bonus.text == AwakeningDisplay.form_bonus(_game.ui_catalog().awakening.forms.luan_chuyen)
		and page._bonus.modulate == AwakeningDisplay.MINT
		and page._effects_frame.accessibility_name.ends_with(_shell.tr("awakening.formation_active")),
		"The Effects panel shows green active bonus with no inactive suffix when all ten positions and Rune gates match.")
	await _capture("awakening-formation-active")


func _refinement(subtabs: RefCounted) -> void:
	await _tap(_screen._tabs[2])
	var page := _screen._refinement
	_check(_screen._subtabs.is_locked(3) and not page._buy.is_visible_in_tree(),
		"TS5 Refinement hides the purchase and keeps the feature sealed.")
	_checkpoint(6)
	await _tap(_screen._tabs[2])
	await _tree.process_frame
	await _tree.process_frame
	_check(page._buy.disabled, "Refinement also needs that Rune to Ascend.")
	subtabs.check_refinement_requirement(page, 0, 1, &"danger")
	_game._state.runes.blood.ascension = 1
	_game.state_changed.emit()
	_check(not page._buy.disabled and page._quote.price == 1, "Rank 1 has the real price and Ascension gate.")
	subtabs.check_refinement_requirement(page, 1, 1, &"success")
	await _tap(page._buy)
	await _tap(page._buy)
	_check(_game.snapshot().awakening.ranks == {"blood": 1} and page._buy.disabled,
		"A repeat cannot buy the next rank at the previous Ascension.")
	_game._state.runes.blood.ascension = 0
	_game.state_changed.emit()
	for locale: String in ["en", "vi"]:
		_shell._set_language(locale)
		await _tree.process_frame
		await _tree.process_frame
		subtabs.check_refinement_requirement(page, 0, 2, &"danger")
	_check(page._slots[0].get_theme_stylebox(&"normal") == page._slots[0]._selected
		and page._slots[1].get_theme_stylebox(&"normal") == page._slots[1]._neutral,
		"Refinement uses the shared selected and neutral tile frames.")
	await subtabs.check_refinement_layout(page)
	await _capture("awakening-refinement")
	_game._state.awakening.ranks.blood = int(page._config.rank_cap)
	_game.state_changed.emit()
	_check(page._buy.disabled and not page._requirement.visible and not page._buy_icon.visible
		and page._buy_label.text == _shell.tr("action.buy_max"), "At the rank cap only the disabled MAX label is shown.")
	_game._state.awakening.ranks.blood = 1
	_game.state_changed.emit()


func _checkpoint(ts: int) -> void:
	_game._state.rebirth_count = ts
	_game._state.awakening.ts = ts
	_game._state.economy.soul_shards = BigNumber.parse("40")
	_game.state_changed.emit()


func _open_runes() -> void:
	for rune: RuneState in _game._state.runes.values():
		rune.unlocked = true
	_game.state_changed.emit()


func _fund(amount: String) -> void:
	_game._state.economy.essence = BigNumber.parse(amount)
	_game.state_changed.emit()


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
		if flag.begins_with("--capture-awakening-dir="):
			await RenderingServer.frame_post_draw
			var file := flag.trim_prefix("--capture-awakening-dir=").path_join(name + ".png")
			_check(_tree.root.get_texture().get_image().save_png(file) == OK, "Could not save " + name)


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)
