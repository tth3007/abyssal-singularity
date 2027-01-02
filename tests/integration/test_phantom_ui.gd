extends RefCounted


static func run(suite: RefCounted, shell: MainShell) -> void:
	suite._resize(Vector2i(360, 800))
	shell._set_language("vi")
	await suite._tap(shell.find_child("GmEntry", true, false))
	await suite._tap(shell.page.tabs.buttons[0])
	await suite._tap(suite._find("phantom-ready"))
	var page := shell._singularity
	await suite._tap(shell._navigation.tabs[2])
	await suite._tap(page._tabs.buttons[3])
	var screen := page._phantoms
	var rows := screen.rows
	suite._check(screen.visible and rows["rune"].quote.cost.compare(BigNumber.parse("30")) == 0
		and rows["soul_shop"].action.disabled and rows["talent"].action.disabled, "DP3 Phantom screen correct gates")
	await suite._capture("phantom-vi")
	await suite._tap(rows["rune"].action)
	var modal := shell._dialog._dialog
	suite._check(PhantomScreen.ART["rune"] != preload("res://assets/ui/concept/essence.png")
		and modal._icon.texture == PhantomScreen.ART["rune"], "Rune training has distinct matching list and title icon")
	suite._check(modal.visible and shell._dialog._phantom_panel._table._rows.size() == 2
		and not shell._dialog._phantom_panel.warning.button_pressed, "Three-column Energy and Amplification warning")
	var table := shell._dialog._phantom_panel._table
	for i: int in range(1, 3):
		var caption: Label = table._cells[i][0]
		suite._check(caption.get_child_count() == 1 and caption.get_child(0) is TextureRect
			and caption.self_modulate.a == 0.0 and not caption.accessibility_name.is_empty()
			and caption.get_child(0).texture == table.caption_icons[i - 1], "Icon-only accessible warning caption")
		var indicator := caption.get_child(0) as TextureRect
		suite._check(caption.get_global_rect().encloses(indicator.get_global_rect())
			and indicator.get_global_rect().get_center().distance_to(caption.get_global_rect().get_center()) <= 1.0, "Caption icon fully visible and centered")
	await suite._capture("phantom-warning-vi")
	await suite._tap(shell._dialog._phantom_panel.warning)
	await suite._tap(modal._cancel)
	suite._check(shell._game._state.phantoms.owned.is_empty() and shell._game.phantoms.warning_enabled(), "Cancel summon spends nothing and does not suppress future warning")
	await suite._tap(rows["rune"].action)
	await suite._tap(modal._confirm)
	suite._check(rows["rune"].owned and rows["rune"].enabled and shell._game._state.purification.energy.compare(BigNumber.parse("19970")) == 0,
		"Purchase and default Rune on in actual UI")
	await suite._tap(rows["rune"].off)
	suite._check(not rows["rune"].enabled, "Toggle off")
	await suite._tap(rows["rebirth"].action)
	await suite._tap(modal._confirm)
	suite._check(rows["rebirth"].owned and not rows["rebirth"].enabled and screen.minimum.visible, "Rebirth starts off")
	await suite._tap(rows["rebirth"].on)
	suite._check(not rows["rebirth"].enabled and rows["rebirth"].notice.visible and screen.minimum.has_focus(), "Invalid enable error inline and threshold focused")
	await suite._capture("dual-phantom-error-vi")
	await suite._tap(page._tabs.buttons[0])
	await suite._tap(page._tabs.buttons[3])
	suite._check(rows["rebirth"].notice.text == TranslationServer.translate("phantom.threshold_required"), "N6 old error cleared on tab change")
	screen.minimum.text = "2"
	await suite._tap(screen.minimum_apply)
	await suite._tap(rows["rebirth"].on)
	suite._check(rows["rebirth"].enabled and shell._game._state.phantoms.minimum_reward.compare(BigNumber.parse("2")) == 0, "Confirm positive threshold then enable")
	await suite._capture("phantom-purchased-vi")
	await suite._tap(shell._navigation.tabs[0])
	await suite._tap(shell.find_child("GmEntry", true, false))
	await suite._tap(shell.page.tabs.buttons[0])
	await suite._tap(suite._find("phantom-all"))
	await suite._tap(shell._navigation.tabs[2])
	await suite._tap(page._tabs.buttons[3])
	suite._check(not rows["soul_shop"].action.disabled and not rows["talent"].action.disabled, "DP7 all skills open")
	await suite._capture("phantom-all-vi")
	suite._resize(Vector2i(320, 568))
	shell._set_language("en")
	await suite._settle()
	suite._check(page.size.x <= shell._scroll.size.x and rows["talent"].action.size.y >= 44, "Narrow EN no horizontal overflow")
	await suite._tap(shell._navigation.tabs[0])
	await preload("res://tests/integration/test_balance_ui.gd").run(suite, shell)
	await preload("res://tests/integration/test_dual_priority_ui.gd").run(suite, shell)

	await preload("res://tests/integration/test_dual_priority_b.gd").run(suite, shell)
	await preload("res://tests/integration/test_extreme_ui.gd").run(suite, shell)
	await preload("res://tests/integration/test_dual_proposals_ui.gd").run(suite, shell)
	await _warning_settings(suite, shell)
	await _rounding_review(suite, shell)



static func _warning_settings(suite: RefCounted, shell: MainShell) -> void:
	await suite._tap(shell._navigation.tabs[0])
	for dims: Vector2i in [Vector2i(720, 1600), Vector2i(720, 1280)]:
		for locale: String in ["vi", "en"]:
			suite._resize(dims)
			shell._set_language(locale)
			await suite._tap(shell._runes._orbit._settings)
			await suite._settle()
			var settings := shell._settings
			suite._check(settings._warning_row.visible and settings._warning_on.size == settings._motion_on.size
				and settings._warning_off.size == settings._motion_off.size,
				"Phantom warning uses the same two buttons as effects.")
			await suite._tap(settings._warning_off)
			suite._check(not shell._game.phantoms.warning_enabled() and settings._warning_off.button_pressed
				and not settings._warning_on.button_pressed, "Warning off updates live preference.")
			await suite._tap(settings._warning_on)
			suite._check(shell._game.phantoms.warning_enabled() and settings._warning_on.button_pressed
				and not settings._warning_off.button_pressed, "Warning on updates live preference.")
			await suite._capture("qa122-settings-%s-%s" % [dims.y, locale])
			await suite._tap(settings._close)
	suite._resize(Vector2i(360, 800))
	shell._set_language("vi")



static func _rounding_review(suite: RefCounted, shell: MainShell) -> void:
	var game := shell._game
	for locale: String in ["vi", "en"]:
		suite._resize(Vector2i(720, 1600))
		shell._set_language(locale)
		await suite._tap(shell._navigation.tabs[0])
		shell._session.command("scenario", "ts10-transcendence")
		shell._session.command("cycle", "10")
		shell._session.command("essence", "1e100")
		await suite._settle()
		var fixed := "1,25" if locale == "vi" else "1.25"
		await suite._tap(shell._navigation.tabs[2])
		await suite._tap(shell._singularity._tabs.buttons[0])
		await suite._tap(shell._singularity._milestones_button)
		suite._check(shell._dialog._breakthrough_panel._array._rows[0].caption.text.contains(fixed),
			"DP1 milestone fixed coefficient remains exact.")
		await suite._capture("qa122-rounding-milestone-" + locale)
		await suite._tap(shell._dialog._dialog._close)
		await suite._tap(shell._singularity._action)
		suite._check(shell._dialog._breakthrough_panel._unlock_box.visible
			and shell._dialog._breakthrough_panel._unlock_text.text.contains(fixed), "DP1 unlock preview uses the same precise fixed coefficient.")
		await suite._capture("qa122-rounding-breakthrough-" + locale)
		await suite._tap(shell._dialog._dialog._close)
		await suite._tap(shell._navigation.tabs[0])
		await suite._tap(shell._runes._orbit._talent)
		shell._talent._select("huyet_no")
		await suite._settle()
		var row := shell._talent._comparison._rows[0]
		suite._check(row[1] == "1" and row[2] == ("1,15" if locale == "vi" else "1.15"),
			"Huyet No first purchase comparison preserves 15 percent.")
		await suite._capture("qa122-rounding-talent-" + locale)
		await suite._tap(shell._talent._close)
		var view := game.ui_snapshot("x1", "runes")
		view.stats.speed = 0.12
		shell._header.refresh(view, ResetPreview.rebirth_snapshot(game))
		await suite._settle()
		var expected := shell.tr("header.speed_format") % ("0,12" if locale == "vi" else "0.12")
		suite._check(shell._header._stats[2].text == expected, "Header speed below one retains two decimals.")
		await suite._tap(shell._header._stats[2])
		suite._check(shell._stat_popover._value.text == expected, "Speed popup shares header precision.")
		await suite._capture("qa122-rounding-speed-" + locale)
		shell._stat_popover.dismiss(false)
		shell._refresh()
	suite._resize(Vector2i(360, 800))
	shell._set_language("vi")
	shell._session.command("scenario", "phantom-all")
	await suite._settle()
