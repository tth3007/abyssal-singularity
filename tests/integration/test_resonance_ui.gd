extends RefCounted

var _failures := PackedStringArray()
var _tree: SceneTree
var _shell: MainShell


func run(driver: RefCounted, tree: SceneTree, shell: MainShell, game: GameManagerNode) -> PackedStringArray:
	_tree = tree
	_shell = shell
	var locale := TranslationServer.get_locale()
	var viewport := tree.root.size
	_check(shell._navigation.tabs.all(func(tab: Button) -> bool:
		return tab.visible and tab.text.is_empty() and (tab as FooterTab).artwork != null and not tab.accessibility_name.is_empty()
	), "First Rebirth must show five accessible icon-only tabs.")
	await _tap(shell._navigation.tabs[1])
	await _tap(shell._awakening._tabs[0])
	_check(shell._awakening._resonance.visible, "Touch must open Resonance after the first Rebirth.")
	var rows := shell._awakening._resonance._rows
	_check(rows.size() == 5 and shell._awakening._resonance._count.text == shell.tr("resonance.slots") % [0, 2],
		"Resonance starts with five configured pairs and two empty slots.")
	await _tap(rows.frost_storm.action)
	await _tap(rows.blood_flame.action)
	_check(rows.frost_storm.action.disabled and rows.blood_flame.action.disabled
		and game.snapshot().resonance_links.is_empty(), "Zero or one open Rune blocks linking.")
	await driver._capture("resonance-locked-members")
	await _tap(shell._navigation.tabs[0])
	_check(shell._runes._pair_chips._shown.is_empty(), "No active pair means no chip.")
	await _tap(shell._navigation.tabs[0])
	await _tap(shell._runes._orbit._settings)
	await _tap(shell._settings._motion_off)
	_check(game.snapshot().reduced_motion, "Touch must persist reduced motion.")
	await _tap(shell._navigation.tabs[0])
	driver._fund("1e13")
	await _tap(shell._runes._orbit.get_node("flame") as Button)
	await _tap(shell._runes._card._action)
	await _tap(shell._dialog._dialog._close)
	await _tap(shell._navigation.tabs[1])
	await _tap(shell._awakening._tabs[0])
	await _tap(rows.blood_flame.action)
	await _tap(shell._navigation.tabs[0])
	_check(shell._runes._pair_chips._shown.size() == 1, "One active pair shows one chip.")
	await _visual_states(driver, game)
	driver._fund("1e13")
	for rune_id: String in ["light", "nature", "frost", "storm", "shadow", "soul", "time", "void"]:
		await _tap(shell._runes._orbit.get_node(rune_id) as Button)
		await _tap(shell._runes._card._action)
		await _tap(shell._dialog._dialog._close)
	await _tap(shell._navigation.tabs[1])
	await _tap(shell._awakening._tabs[0])
	await _buy_permissions(driver, game, 2, ["frost_storm"])
	await _tap(rows.frost_storm.action)
	_check(rows.frost_storm._status.text == shell.tr("resonance.active") and
		rows.blood_flame._status.text == shell.tr("resonance.active") and rows.time_void.action.disabled,
		"Two open pairs can activate and occupy both slots.")
	await _tap(rows.blood_flame.action)
	_check(game.snapshot().resonance_links == ["frost_storm"], "Touch disconnects an existing link.")
	await _tap(shell._navigation.tabs[0])
	_check(shell._runes._orbit._energy._pairs.size() == 1, "An inactive link has no orbit connector.")
	await _tap(shell._navigation.tabs[1])
	await _tap(shell._awakening._tabs[0])
	await _tap(rows.blood_flame.action)
	_check(rows.blood_flame._pulse == null and rows.blood_flame._line.scale == Vector2.ONE,
		"Reduced motion prevents decorative link motion.")
	await _orbit_effects(driver, game)
	await _portraits(driver)
	tree.root.size = viewport
	tree.root.content_scale_size = Vector2i(320, 568)
	shell._set_language(locale)
	return _failures


func _visual_states(driver: RefCounted, game: GameManagerNode) -> void:
	var orbit := _shell._runes._orbit
	var flame := orbit.get_node("flame") as RuneTarget
	var light := orbit.get_node("light") as RuneTarget
	var nature := orbit.get_node("nature") as RuneTarget
	var blood := orbit.get_node("blood") as RuneTarget
	_check(game.buy_levels("flame", "max").ok and game.preview_ascension("flame").ok,
		"The state fixture must reach the real Flame Ascension preview.")
	driver._fund("1e4")
	await _tap(blood)
	_check(light._seal._state == SealOverlay.State.READY and nature._seal._state == SealOverlay.State.SEALED
		and light.accessibility_name.contains(_shell.tr("status.unlock_ready")),
		"The live price must distinguish affordable and unaffordable sealed Runes.")
	_check(orbit._energy._pairs == [Vector2i(0, 1)] and not orbit._energy.is_processing()
		and not flame._lotus.visible and not blood._lotus.visible
		and flame.accessibility_name.contains(_shell.tr("status.ascend_ready")),
		"An eligible Rune announces Ascension without showing a lotus on the orbit.")
	await driver._capture("v12-orbit-status-vi")
	await _tap(_shell._dialog._dialog._close)
	await _tap(flame)
	_check(_shell._runes._card.entry.id == "flame" and not _shell._runes._card._ascend.disabled,
		"The decorative badge preserves selection and agrees with the Ascension action.")
	_check(game.ascend("flame").ok and not flame._lotus.visible and _shell._runes._card._ascend.disabled,
		"Committing Ascension immediately removes the now-ineligible lotus.")
	driver._fund("1")
	_check(light._seal._state == SealOverlay.State.SEALED and not game.snapshot().runes.light.unlocked,
		"Falling below the quote restores silver on the still-sealed Rune.")
	await _tap(_shell._dialog._dialog._close)


func _orbit_effects(driver: RefCounted, game: GameManagerNode) -> void:
	_tree.root.size = Vector2i(360, 800)
	_tree.root.content_scale_size = Vector2i(320, 568)
	_shell._set_language("vi")
	await _tap(_shell._navigation.tabs[0])
	driver._fund("1e1000")
	for entry: Dictionary in _shell._runes.entries:
		if not game.snapshot().runes[entry.id].unlocked:
			_check(game.buy_rune(entry.id).ok, "Active-pair fixture must unlock all ten Runes.")
	await _buy_permissions(driver, game, 7, ["shadow_soul", "time_void"])
	var rows := _shell._awakening._resonance._rows
	for pair_id: String in ["blood_flame", "frost_storm", "shadow_soul", "time_void"]:
		await _tap(rows[pair_id].action)
	await _tap(_shell._navigation.tabs[0])
	var orbit := _shell._runes._orbit
	var chips := _shell._runes._pair_chips
	_check(orbit._energy._pairs.size() == 2 and not orbit._energy.is_processing()
		and chips._shown.size() == 2, "Two active links remain visible and static with motion off.")
	_check(chips._chips[0].accessibility_name == "Nguyệt Ấn · Nhật Ấn"
		and chips._chips[1].accessibility_name == "Tuế Ấn · Hư Không Ấn",
		"Active chips show both renamed pairs in Vietnamese.")
	_check(chips._icons[0][0].texture == rows.shadow_soul._first_icon.texture
		and chips._icons[0][1].texture == rows.shadow_soul._second_icon.texture
		and chips._icons[1][0].texture == rows.time_void._first_icon.texture
		and chips._icons[1][1].texture == rows.time_void._second_icon.texture,
		"Active chip portraits match the approved artwork in the Resonance rows.")
	await driver._capture("v9-all-runes-crossed-links")
	await _tap(chips._chips[0])
	var popover := _shell._stat_popover
	_check(popover.visible and popover._description.text == chips._chips[0].accessibility_description
		and popover._icon.texture == rows.shadow_soul._first_icon.texture,
		"An orbit effect chip explains its configured effect.")
	await driver._capture("v9-resonance-effect")
	await _tap(popover._close)
	_check(not popover.visible, "Compact close dismisses the orbit effect tooltip.")
	await _tap(_shell._navigation.tabs[0])
	await _tap(_shell._runes._orbit._settings)
	await driver._capture("v9-settings-off")
	await _tap(_shell._settings._motion_on)
	_check(not game.snapshot().reduced_motion, "Turning orbit effects on clears the stored reduced-motion bit.")
	await driver._capture("v9-settings-on")
	await _tap(_shell._navigation.tabs[0])
	_check(orbit._energy.is_processing(), "Turning orbit effects on resumes the active paths.")
	await driver._capture("v9-orbit-motion-on")


func _buy_permissions(driver: RefCounted, game: GameManagerNode, ts: int, ids: Array[String]) -> void:
	# Set only the completed-cycle checkpoint; purchase and activate through the real UI.
	game._state.rebirth_count = ts
	game._state.awakening.ts = ts
	game._state.economy.soul_shards = BigNumber.parse("50")
	game.state_changed.emit()
	await _tap(_shell._navigation.tabs[1])

	for id: String in ids:
		var price := _shell._shop._resonance.find_child("Buy_" + id, true, false) as Button
		_shell._shop._scroll.ensure_control_visible(price)
		await _tree.process_frame
		await driver._click(price)
		_check(id in game.snapshot().awakening.purchased_pairs, "Soul Hall must grant permission " + id)
	await _tap(_shell._navigation.tabs[1])
	await _tap(_shell._awakening._tabs[0])


func _portraits(driver: RefCounted) -> void:
	var shell := _shell
	for locale: String in ["en", "vi"]:
		shell._set_language(locale)
		for viewport: Vector2i in [Vector2i(320, 568), Vector2i(320, 640), Vector2i(360, 800), Vector2i(412, 915)]:
			_tree.root.size = viewport
			_tree.root.content_scale_size = Vector2i(320, 568)
			await _tap(shell._navigation.tabs[1])
			await _tap(shell._awakening._tabs[0])
			await _tree.process_frame
			var heading_group := shell._awakening._title.get_parent() as Control
			_check(shell._awakening._subtabs._compact_title.visible if shell.size.y < 590.0 else
				absf(heading_group.get_global_rect().get_center().x - shell._awakening._resonance.get_global_rect().get_center().x) <= 0.5,
				"Resonance centers title in normal/short layout.")
			var bounds := shell._content.get_global_rect().grow(1.0)
			for tab: Button in shell._navigation.tabs:
				_check(bounds.encloses(tab.get_global_rect()), "Footer clipped at %s (%s)." % [viewport, locale])
			for row: ResonancePairRow in shell._awakening._resonance._rows.values():
				var rect := row.get_global_rect().grow(1.0)
				_check(rect.position.x >= bounds.position.x - 1.0 and rect.end.x <= bounds.end.x + 1.0,
					"Resonance row clipped at %s (%s)." % [viewport, locale])
				_check(rect.encloses(row.action.get_global_rect()) and row.action.size.y >= 44,
					"Resonance action outside its touch area at %s (%s)." % [viewport, locale])
			if viewport == Vector2i(360, 800):
				var note := shell._awakening._resonance._note
				shell._scroll.ensure_control_visible(note)
				await _tree.process_frame
				await _tree.process_frame
				_check(shell._scroll.get_global_rect().grow(1.0).encloses(note.get_global_rect()),
					"All five pairs and note are reachable on the real 320-wide canvas.")
				shell._scroll.scroll_vertical = 0
			var suffix := "%dx%d-%s" % [viewport.x, viewport.y, locale]
			await driver._capture("resonance-" + suffix)
			await _tap(shell._navigation.tabs[0])
			await _tap(shell._runes._orbit.get_node("blood") as Button)
			await _tap(shell._dialog._dialog._close)
			shell._apply_insets(Vector4(0, 24, 0, 48))
			await _tree.process_frame
			await _tree.process_frame
			var safe := Rect2(0, 24, shell.size.x, shell.size.y - 72).grow(0.5)
			_check(safe.encloses(shell._navigation.get_global_rect()),
				"Active link chips must keep the Rune footer inside the safe area at %s." % suffix)
			var chips := shell._runes._pair_chips._chips
			var orbit_width := shell._runes._orbit.size.x
			_check(is_equal_approx(chips[0].position.y, chips[1].position.y)
				and is_equal_approx(chips[0].position.x, orbit_width - chips[1].get_rect().end.x),
				"Two chip targets sit at opposite upper corners at %s." % suffix)
			for chip: Button in chips:
				_check(chip.get_global_rect().size == Vector2(48, 44) and chip.text.is_empty()
					and chip.get_child(0).get_child_count() == 2 and not chip.accessibility_description.is_empty()
					and safe.encloses(chip.get_global_rect()),
					"Chip keeps only its two icons, an accessible bonus, and a 48×44 orbit target at %s." % suffix)
				for mode: Button in shell._runes._modes:
					_check(not chip.get_global_rect().intersects(mode.get_global_rect()),
						"Effect chip and buy-mode targets stay separate at %s." % suffix)
				for target: RuneTarget in shell._runes._orbit._buttons:
					var hitbox := chip.get_global_rect()
					var closest := target.get_global_rect().get_center().clamp(hitbox.position, hitbox.end)
					_check(not target._has_point(closest - target.global_position),
						"Effect chip %s overlaps %s %s at %s." % [chip.get_global_rect(), target.name, target.get_global_rect(), suffix])
			if locale == "vi" and viewport.x == 320:
				await driver._capture("v9-narrow-safe-area")
			shell._apply_insets(Vector4.ZERO)
			if viewport.x == 320:
				await _tap(shell._runes._orbit.get_node("void") as Button)
				var card := shell._runes._card
				card._refresh_stats({"level": 1234567890, "ascension": 1234567890}, {"cap": 1234567899})
				card._fit_title()
				await _tree.process_frame
				await _tree.process_frame
				_check(card._stat_row.get_global_rect().end.x <= card._title_row.get_global_rect().end.x + 0.5
					and card._stat_row.global_position.y >= card._title_row.get_global_rect().end.y,
					"Long Void name, level and Ascension values fit together at %s." % suffix)
				await _tap(shell._dialog._dialog._close)
			_check(not shell._runes._card.find_children("*", "Control", true, false).any(
				func(node: Node) -> bool: return node is MasteryDetail and node.is_visible_in_tree()
			),
				"MVP1 must keep Mastery milestones hidden at %s (%s)." % [viewport, locale])
			print("Checked Resonance and Rune detail at %s." % suffix)


func _tap(button: BaseButton) -> void:
	var scroll := _shell._scroll
	if scroll.is_ancestor_of(button):
		scroll.ensure_control_visible(button)
	await _tree.process_frame
	await _tree.process_frame
	var old_emulation := Input.emulate_mouse_from_touch
	Input.emulate_mouse_from_touch = true
	for pressed: bool in [true, false]:
		var event := InputEventScreenTouch.new()
		event.pressed = pressed
		event.position = button.get_global_rect().get_center()
		Input.parse_input_event(event.xformed_by(_tree.root.get_stretch_transform()))
		Input.flush_buffered_events()
	await _tree.process_frame
	Input.emulate_mouse_from_touch = old_emulation


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)
