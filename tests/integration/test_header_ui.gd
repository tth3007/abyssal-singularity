extends RefCounted

var _driver: RefCounted
var _tree: SceneTree
var _shell: MainShell
var _game: GameManagerNode


func run(driver: RefCounted, tree: SceneTree, shell: MainShell, game: GameManagerNode) -> void:
	_driver = driver
	_tree = tree
	_shell = shell
	_game = game
	_check_liquid_and_footer()
	await _header_help()
	await _wallet_help()
	await _extended_amounts()


func _header_help() -> void:
	var header := _shell._header
	var popover := _shell._stat_popover
	for locale: String in ["en", "vi"]:
		_shell._set_language(locale)
		for index: int in header._stats.size():
			var button := header._stats[index]
			_driver._check(button.text.begins_with("×") == (index == 0) and not button.text.begins_with("^")
				and (index != 2 or button.text.ends_with(" / giây" if locale == "vi" else " / s")), "Header shows the multiplier marker and correct speed unit.")
			await _driver._click(button)
			_driver._check(popover.visible and popover._index == index, "Each stat opens its own explanation.")
			_driver._check(popover._example.visible and not popover._example.text.is_empty()
				and not popover._scroll.get_v_scroll_bar().visible,
				"Each explanation shows a concise worked example.")
			if index == 0 and locale == "en":
				var mastery: Dictionary = _game.snapshot().runes.blood.mastery
				_game._process(10.0)
				_driver._check(popover.visible and _game.snapshot().runes.blood.mastery != mastery,
					"Production and hidden Mastery must advance while the stat explanation is open.")
			if index == 0 and locale == "vi":
				await _driver._capture("stat-popover")
			if index == 2:
				await _check_speed_note(locale)
			match index:
				0:
					await _driver._click(popover._close)
				1:
					await _driver._click(_shell._navigation.tabs[0])
					await _driver._click(_shell._runes._orbit._settings)
					_driver._check(_shell._settings.visible, "Outside tap dismisses the tooltip and reaches Settings.")
					await _driver._click(_shell._navigation.tabs[0])
				2:
					_tree.root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
			_driver._check(not popover.visible and not _shell._dialog.is_open(), "Dismissal clears stat %d in %s immediately." % [index, locale])
			await _tree.process_frame


func _check_speed_note(locale: String) -> void:
	var popover := _shell._stat_popover
	var original_size := _tree.root.size
	for portrait: Vector2i in [Vector2i(320, 568), Vector2i(320, 640), Vector2i(360, 800), Vector2i(412, 915)]:
		_tree.root.size = portrait
		_tree.root.content_scale_size = Vector2i(320, 568)
		await _tree.process_frame
		await _tree.process_frame
		_driver._check(popover._scroll.get_global_rect().grow(0.5).encloses(popover._example.get_global_rect())
			and not popover._scroll.get_v_scroll_bar().visible,
			"Speed note fits without a scrollbar at %s (%s)." % [portrait, locale])
	_tree.root.size = original_size
	_tree.root.content_scale_size = Vector2i(320, 568)
	await _tree.process_frame
	await _driver._capture("stat-speed-" + locale)


func _wallet_help() -> void:
	var header := _shell._header
	var popover := _shell._stat_popover
	for locale: String in ["en", "vi"]:
		_shell._set_language(locale)
		for index: int in header.wallets.size():
			if not header.wallets[index].is_visible_in_tree():
				continue
			var before := _game.snapshot()
			await _driver._click(header.wallets[index])
			_driver._check(popover.visible and popover._wallet_index == index
				and popover._wallet_rows.values[0].text == header._full_wallet_values[index]
				and popover._wallet_rows.values[1].text == (
					_shell.tr("purification.rate_hour") % header._full_wallet_details[index] if index == 3 else (
					_shell.tr("header.income_format") % header._full_wallet_details[index] if index == 0 else header._full_wallet_details[index]))
				and _game.snapshot() == before, "Wallet info uses current data without changing progress.")
			await _driver._capture("wallet-%d-%s" % [index, locale])
			await _driver._click(popover._close)
			_driver._check(not popover.visible and not header.wallets[index].has_focus(), "Touch close clears focus.")



func _extended_amounts() -> void:
	var original := _tree.root.size
	var huge := {"m": "1.2345", "e": "9223372036854775806"}
	var header := _shell._header
	var view := _game.ui_snapshot("x1", "runes")
	view.economy.essence = huge
	view.stats.income = huge
	view.stats.multiplier = huge
	view.stats.speed = 1.98738333333333
	var quote := {"ok": true, "reward": huge}
	for locale: String in ["en", "vi"]:
		_shell._set_language(locale)
		for portrait: Vector2i in [Vector2i(320, 568), Vector2i(320, 640), Vector2i(360, 800), Vector2i(412, 915)]:
			_tree.root.size = portrait
			_tree.root.content_scale_size = Vector2i(320, 568)
			await _tree.process_frame
			header.refresh(view, quote)
			await _tree.process_frame
			await _tree.process_frame
			for label: Label in [header._amounts[0], header._secondary[0], header._secondary[1]]:
				_driver._check(UiParts.text_width(label, label.get_theme_font_size(&"font_size")) <= label.size.x,
					"Compact scientific values fit at %s (%s): %s." % [portrait, locale, label.text])
			var countdown := _shell._runes._card._cycle_bar.remaining
			_driver._check(UiParts.text_width(countdown, countdown.get_theme_font_size(&"font_size")) <= countdown.size.x
				and countdown.get_line_count() == 1,
				"Localized Rune countdown fits at %s (%s)." % [portrait, locale])
			var speed := header._stats[2]
			var speed_width := speed.get_theme_font(&"font").get_string_size(speed.text,
				HORIZONTAL_ALIGNMENT_LEFT, -1, speed.get_theme_font_size(&"font_size")).x
			var occupied := speed.get_theme_constant(&"icon_max_width") + speed.get_theme_constant(&"h_separation") \
				+ speed.get_theme_stylebox(&"normal").get_minimum_size().x
			_driver._check(speed_width + occupied <= speed.size.x
				and speed.text == ("2 / giây" if locale == "vi" else "2 / s"),
				"Localized speed fits at %s (%s)." % [portrait, locale])
			_driver._check(header.full_stat_values[2] == speed.text,
				"Header and speed popup share identical one-decimal output.")
			var popup := _shell._stat_popover
			popup.open(2, speed, header.full_stat_values)
			await _tree.process_frame
			await _tree.process_frame
			_driver._check(popup._value.text == header.full_stat_values[2]
				and popup._value.get_line_count() == 1
				and popup._panel.get_global_rect().encloses(popup._scroll.get_global_rect()),
				"Speed regression: value is compact and body stays inside the frame.")
			if portrait == Vector2i(360, 800) and locale == "vi":
				await _driver._capture("stat-speed-regression-vi")
			popup.dismiss(false)
			_driver._check(header._full_wallet_values[0].ends_with(huge.e),
				"The wallet note retains the full exponent.")
	_tree.root.size = original
	_tree.root.content_scale_size = Vector2i(320, 568)
	_shell._refresh()
	await _tree.process_frame


func _check_liquid_and_footer() -> void:
	var tabs := _shell._navigation.tabs
	var edges := [-1, 0, 0, 0, 1]
	for index: int in tabs.size():
		var tab := tabs[index] as FooterTab
		_driver._check(tab.rail_edge == edges[index] and tab.show_separator == (index > 0),
			"Only the rail owns the outer footer corners, with dividers between all tabs.")
	var state := _game._state.runes.blood
	var original_phase := state.phase
	var cycle := _shell._runes._card._cycle_bar
	var original_clock := _game._runtime._clock
	# Exercise the live frame sample and two deterministic rounding boundaries.
	for clock_fixture: GameClock in [original_clock,
			GameClock.new(original_clock.step_seconds, 0.2 - 0.000000000001),
			GameClock.new(original_clock.step_seconds, original_clock.step_seconds - 0.000000000001)]:
		_game._runtime._clock = clock_fixture
		for case: Vector2 in [Vector2(44, 0.2), Vector2(44, 0.8), Vector2(44, 0.04),
				Vector2(45, 0.25), Vector2(45, 0.50), Vector2(46, 0.1)]:
			_game._state.soul_upgrades.speed = int(case.x)
			state.phase = case.y
			_shell._refresh()
			var view := _game.ui_snapshot("x1", "runes")
			var timing: Dictionary = view.cycle_timing.blood
			var seconds: float = timing.remaining
			var expected := 1.0
			if case.x < 45:
				expected = case.y
				if not view.reduced_motion:
					# The display advances between fixed ticks but cannot wrap before the next commit.
					var elapsed: float = timing.committed_remaining - seconds
					var advance: float = elapsed / timing.period
					if timing.committed_remaining <= timing.step:
						advance = minf(advance, (1.0 - case.y) * elapsed / timing.committed_remaining)
					expected = minf(0.9999999999999999, case.y + advance)
			_driver._check(is_equal_approx(_shell._runes._rows[0]._cycle_fraction, expected),
				"Overview meter uses the same committed timing and full-period cap as the detail bar.")
			_driver._check(is_equal_approx(cycle.bar.ratio, expected) and state.phase == case.y,
				"The visual period cap preserves committed phase and presents interpolated progress below one cycle per second.")
			# A value microscopically above an exact tenth is that tenth, not an extra 0.1s.
			# Keep at least one tenth until the simulation commits the next cycle.
			var scaled := seconds * 10.0
			var nearest := roundf(scaled)
			if absf(scaled - nearest) <= 0.00000001:
				scaled = nearest
			var expected_tenths := maxi(1, ceili(scaled))
			var expected_time := UiParts.localized_decimal("%.1f" % (expected_tenths / 10.0))
			_driver._check(cycle.remaining.text == _shell.tr("rune.cycle_short") % expected_time,
				"The visual cap leaves the live countdown intact. remaining=%.12f expected=%s actual=%s" % [seconds, expected_time, cycle.remaining.text])
	_game._runtime._clock = original_clock
	state.phase = original_phase
	_game._state.soul_upgrades.erase("speed")
	_shell._refresh()
