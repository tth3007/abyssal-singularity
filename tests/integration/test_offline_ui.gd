extends RefCounted

const LAYOUT_TEST = preload("res://tests/integration/test_rune_hotfix_layout.gd")


func run(driver: RefCounted, tree: SceneTree, shell: MainShell, game: GameManagerNode) -> void:
	await driver._click(shell._runes._orbit._buttons[0])
	var selected := shell._runes._orbit._buttons[0]
	var clock := game._clock
	var actual_clock := clock._utc_now
	var wall_time := clock.now()
	clock._utc_now = func() -> int: return wall_time
	game.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	clock._utc_now = func() -> int: return wall_time + 1200
	game.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	shell._refresh()
	var dialog := shell._dialog._dialog
	var before := game.snapshot()
	var mode := shell._mode
	var reports: Array[int] = []
	var record := func(seconds: int, _gain: Dictionary) -> void: reports.append(seconds)
	game.offline_completed.connect(record)
	driver._check(game.is_catching_up() and shell._runes._card._action.disabled
		and shell._dialog._mode == "loading" and not shell._banner.visible,
		"Catch-up must show a modal and disable game actions.")
	await driver._click(shell._navigation.tabs[0])
	await driver._click(shell._runes._orbit._settings)
	await driver._click(shell._header._stats[2])
	await driver._click(shell._runes._modes[2])
	driver._check(shell._section == "runes" and shell._mode == mode
		and not shell._stat_popover.visible and game.snapshot() == before,
		"Footer, stats and buy modes cannot act against the published state during catch-up.")
	game._process(0.0)
	if game.is_catching_up():
		await driver._capture("offline-loading-vi")
	while game.is_catching_up():
		var previous := dialog._loading.value
		game._process(0.0)
		driver._check(dialog._loading.value >= previous and (not game.is_catching_up() or dialog._loading.ratio < 1.0),
			"Offline progress advances monotonically and stays partial during catch-up.")
	game.offline_completed.disconnect(record)
	driver._check(shell._dialog._mode == "offline" and reports == [1200] and not dialog._loading.visible,
		"Committed catch-up must replace its loading modal with one reward report.")
	var restarted := GameManagerNode.new()
	GameBootstrap.start_from_storage(restarted, game._catalog, GameBootstrap.save_directory, clock._utc_now)
	driver._check(not restarted.is_catching_up() and restarted.snapshot() == game.snapshot(),
		"Relaunch at the same timestamp must retain the already-credited reward.")
	restarted.free()
	clock._utc_now = actual_clock
	await tree.process_frame
	await tree.process_frame
	driver._check_dialog()
	var committed: Dictionary = game.snapshot().economy.essence
	var original_size := tree.root.size
	for locale: String in ["en", "vi"]:
		shell._set_language(locale)
		for portrait: Vector2i in LAYOUT_TEST.PORTRAITS:
			tree.root.size = portrait
			tree.root.content_scale_size = Vector2i(320, 568)
			await tree.process_frame
			await tree.process_frame
			var heading_width := dialog._heading.get_theme_font(&"font").get_string_size(
				dialog._heading.text, HORIZONTAL_ALIGNMENT_LEFT, -1, dialog._heading.get_theme_font_size(&"font_size")).x
			driver._check(heading_width <= dialog._heading.size.x and dialog._offline_rewards.duration.label.get_line_count() == 1,
				"Offline report title and duration fit at %s (%s)." % [portrait, locale])
		tree.root.size = original_size
		tree.root.content_scale_size = Vector2i(320, 568)
		await tree.process_frame
		driver._check(dialog._panel.size.y < 260.0 and not dialog._scroll.get_v_scroll_bar().visible
			and not dialog._body.visible,
			"Offline report must fit its two localized lines without redundant copy or an empty body.")
		driver._check(dialog._offline_rewards.duration.label.text == OfflineReport.duration(shell._dialog._seconds)
			and dialog._offline_rewards.values[0].text == "+" + UiParts.compact_number(shell._dialog._gain)
			and not dialog._close.is_visible_in_tree()
			and not dialog._cancel.is_visible_in_tree() and not dialog._confirm.is_visible_in_tree()
			and dialog._claim.visible and dialog._claim.text == shell.tr("offline.claim")
			and dialog._claim.global_position.y >= dialog._offline_rewards.frame.get_global_rect().end.y,
			"The compact report includes the credited Essence and only the Claim action.")
		driver._check(dialog._offline_rewards._divider_segments().is_empty(),
			"A single offline reward does not draw an empty column divider.")
		await driver._capture("offline-" + locale)
	# Render the extended grid with fixture amounts only; never credit them.
	var rewards := OfflineReport.rewards(shell._dialog._gain, BigNumber.parse("1234.567"), 12)
	dialog.show_offline(OfflineReport.duration(28800), rewards)
	await tree.process_frame
	await tree.process_frame
	var grid := dialog._offline_rewards
	driver._check(grid.grid.columns == 2 and grid.values.size() == 3
		and grid.values[0].global_position.y == grid.values[1].global_position.y
		and grid.values[2].global_position.y > grid.values[0].global_position.y
		and grid.values[1].text == ("+1,2K" if TranslationServer.get_locale() == "vi" else "+1.2K")
		and grid.values[2].text == "+12" and game.snapshot().economy.essence == committed,
		"Offline rewards use two columns, compact actual values and a second row for the third reward.")
	var divider := grid._divider_segments()
	driver._check(divider.size() == 2 and divider[0].x == divider[1].x
		and divider[0].y < divider[1].y
		and divider[1].y < grid.grid.get_child(2).position.y,
		"Only a complete two-column reward row has a vertical divider.")
	await driver._capture("offline-reward-grid")
	# Exact two-column preview at the review viewports; no game state mutation.
	for locale: String in ["vi", "en"]:
		shell._set_language(locale)
		for dims: Vector2i in [Vector2i(720, 1600), Vector2i(720, 1280)]:
			tree.root.size = dims
			tree.root.content_scale_size = Vector2i(320, 568)
			dialog.show_offline(OfflineReport.duration(4), OfflineReport.rewards(
				BigNumber.parse("492.2e75").serialize(), BigNumber.parse("1.4e6"), 0))
			await tree.process_frame
			await tree.process_frame
			driver._check(grid._divider_segments().size() == 2,
				"QA123: a two-reward row draws precisely one vertical rule.")
			await driver._capture("qa123-offline-%s-%s" % [dims.y, locale])
	tree.root.size = original_size
	tree.root.content_scale_size = Vector2i(320, 568)
	shell._set_language("vi")
	await tree.process_frame
	shell._dialog.refresh()
	var back := InputEventAction.new()
	back.action = &"ui_cancel"
	back.pressed = true
	shell._dialog._input(back)
	tree.root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await driver._click(shell._navigation.tabs[0])
	await driver._click(shell._runes._orbit._settings)
	driver._check(shell._dialog._mode == "offline" and shell._section == "runes",
		"Offline report stays open until Claim.")
	await driver._click(dialog._claim)
	await driver._click(dialog._claim)
	dialog._claim.pressed.emit()
	driver._check(not shell._dialog.is_open() and not dialog.visible and committed == game.snapshot().economy.essence,
		"Repeated offline Claim leaves the already-applied balance intact and clears the overlay.")
	driver._check(not selected.has_focus() and selected.get_theme_stylebox(&"focus") is StyleBoxEmpty,
		"Closing a report by touch leaves the Rune free of pointer focus.")
	driver._check(tree.root.gui_get_focus_owner() == null, "Touch Claim must leave no focus outline.")
	var after_claim := GameManagerNode.new()
	GameBootstrap.start_from_storage(after_claim, game._catalog, GameBootstrap.save_directory,
		func() -> int: return wall_time + 1200)
	driver._check(not after_claim.is_catching_up() and after_claim.snapshot().economy.essence == committed,
		"Relaunch after repeated Claim restores the same committed Essence without catch-up.")
	after_claim.free()
	await driver._capture("offline-dismissed")
	await driver._click(shell._navigation.tabs[0])
	await driver._click(shell._runes._orbit._settings)
	driver._check(shell._section == "settings", "Footer navigation resumes after the reward is dismissed.")
	await driver._click(shell._navigation.tabs[0])
