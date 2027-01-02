extends RefCounted
## Stress the visible view with detached display snapshots: never change economy formulas.

static func run(suite: RefCounted, shell: MainShell) -> void:
	var game := shell._game
	var big := BigNumber.parse("9.9999e47").serialize()
	await suite._tap(shell._navigation.tabs[0])
	shell._session.command("scenario", "phantom-all")
	shell._session.command("cycle", "10")
	shell._session.command("essence", "9.9999e47")
	shell._session.command("soul_shards", "999999999999")
	for locale: String in ["vi", "en"]:
		shell._set_language(locale)
		for dims: Vector2i in [Vector2i(720, 1600), Vector2i(720, 1280)]:
			suite._resize(dims)
			await suite._settle()
			var view := game.ui_snapshot("x1", "runes")
			view.stats.income = big
			view.stats.multiplier = big
			for id: String in view.rune_actions:
				view.rune_income[id] = big
				view.rune_actions[id].cost = big
				view.rune_actions[id].maxed = false
			shell._header.refresh(view, ResetPreview.rebirth_snapshot(game))
			shell._runes.refresh(view, "x1", false)
			await suite._settle()
			_audit(suite, shell._header, "header %s %s" % [locale, dims.y])
			_audit(suite, shell._runes, "runes %s %s" % [locale, dims.y])
			for row: RuneOverviewRow in shell._runes._rows:
				suite._check(row._name.get_theme_font_size(&"font_size") == 10
					and row.action.get_theme_font_size(&"font_size") <= 10 and row.action.size.y >= 44,
					"UI-FONT: long value and action retain compact text and 44 px target.")
				var income: Label = row._labels[2]
				suite._check(income.text.ends_with("QaDc") and income.tooltip_text == UiParts.wallet_number(big)
					and income.text_overrun_behavior == TextServer.OVERRUN_NO_TRIMMING
					and income.get_theme_font_size(&"font_size") == 10,
					"N9g income preserves complete suffix without ellipsis at %s %s" % [locale, dims.y])
			await suite._capture("extreme-runes-%s-%s" % [dims.y, locale])
			await suite._tap(shell._navigation.tabs[1])
			await suite._settle()
			await suite._capture("font-rebirth-%s-%s" % [dims.y, locale])
			for i: int in 4:
				await suite._tap(shell._awakening._subtabs.buttons[i])
				_audit(suite, shell._awakening, "rebirth %s %s %s" % [i, locale, dims.y])
			await suite._tap(shell._navigation.tabs[2])
			for i: int in 4:
				await suite._tap(shell._singularity._tabs.buttons[i])
				if i == 1:
					var purification: Dictionary = game.ui_snapshot("x1", "singularity").purification
					purification.energy = big
					for id: String in purification.tiers:
						purification.tiers[id].owned = big
						purification.tiers[id].output_per_second = big
					shell._singularity._purification.refresh(purification, game, true)
					await suite._settle()
				_audit(suite, shell._singularity, "singularity %s %s %s" % [i, locale, dims.y])
				if i == 1:
					await suite._capture("extreme-purification-%s-%s" % [dims.y, locale])
					var purification: Dictionary = game.ui_snapshot("x1", "singularity").purification
					purification.energy = BigNumber.parse("5.72e9").serialize()
					purification.amplification = 5.8785
					var values := [["3", "0.012"], ["8250", "24.75"], ["5870000", "11740"], ["304400000", "304400"]]
					var page := shell._singularity._purification
					var index := 0
					for id: String in page.ART.keys():
						purification.tiers[id].owned = BigNumber.parse(values[index][0]).serialize()
						purification.tiers[id].output_per_second = BigNumber.parse(values[index][1]).serialize()
						index += 1
					page.refresh(purification, game, true)
					var header_view := game.ui_snapshot("x1", "singularity")
					header_view.energy_wallet = {"balance": purification.energy,
						"rate": purification.tiers.crystal.output_per_second}
					shell._header.refresh(header_view, ResetPreview.rebirth_snapshot(game))
					await suite._settle()
					suite._check(page._amplification.text == ("×5,9" if locale == "vi" else "×5.9")
						and page._rows["star_realm"].rate.text == page.tr("purification.rate_hour") % "0"
						and page._rows["nebula"].rate.text == (page.tr("purification.rate_hour") % ("43,2" if locale == "vi" else "43.2"))
						and page._rows["star_orb"].rate.text == (page.tr("purification.rate_hour") % ("89,1K" if locale == "vi" else "89.1K"))
						and page._rows["crystal"].rate.text == (page.tr("purification.rate_hour") % ("42,3M" if locale == "vi" else "42.3M"))
						and shell._header._secondary[3].text == (page.tr("purification.rate_hour") % ("1,1B" if locale == "vi" else "1.1B"))
						and page._rows.keys() == ["crystal", "star_orb", "nebula", "star_realm"],
						"TH-B3: hourly incoming rate and energy header; order unchanged.")
					for id: String in page.ART.keys():
						var row: Dictionary = page._rows[id]
						var rate := UiParts.hourly_number(purification.tiers[id].output_per_second)
						var incoming_text: String = shell._header._secondary[3].text if row.target == "energy" else page._rows[row.target].rate.text
						suite._check(row.output_icon.texture == page.ART.get(row.target, page.ENERGY)
							and row.output.text == page.tr("purification.output_hour") % [page.tr("purification." + row.target), rate]
							and incoming_text == page.tr("purification.rate_hour") % rate,
							"TH-B3: displayed output icon and rate match downstream incoming.")
					var tiny := BigNumber.parse("2.5e-7").serialize()
					suite._check(UiParts.hourly_number(tiny) == ("<0,1" if locale == "vi" else "<0.1")
						and UiParts.hourly_number(BigNumber.new().serialize()) == "0",
						"TH-B3: fractional positive output is distinct from zero.")
					_audit(suite, page, "QA123 purification %s %s" % [dims.y, locale])
					_audit(suite, shell._header, "QA123 shared energy header %s %s" % [dims.y, locale])
					suite._check(shell._header.wallets[3].visible and shell._header._energy_rule.visible
						and absf(shell._header.wallets[0].size.x - shell._header.wallets[3].size.x) <= 1.0,
						"Energy and Essence are equally sized, separated header cells.")
					await suite._capture("qa123-purification-%s-%s" % [dims.y, locale])
					# Capture the last rows too when the fourth detail line requires scrolling.
					shell._scroll.scroll_vertical = int(shell._scroll.get_v_scroll_bar().max_value)
					await suite._settle()
					await suite._capture("th-b3-purification-bottom-%s-%s" % [dims.y, locale])
					shell._scroll.scroll_vertical = 0
					purification.tiers.crystal.output_per_second = BigNumber.parse("277.75").serialize()
					header_view.energy_wallet.rate = purification.tiers.crystal.output_per_second
					page.refresh(purification, game, true)
					shell._header.refresh(header_view, ResetPreview.rebirth_snapshot(game))
					await suite._settle()
					suite._check(page._rows["crystal"].output.text == page.tr("purification.output_hour") % [
						page.tr("purification.energy"), "999,9K" if locale == "vi" else "999.9K"],
						"TH-B3: long output keeps name, full value and hour unit.")
					_audit(suite, page, "TH-B3 long output %s %s" % [dims.y, locale])
					await suite._capture("th-b3-purification-long-%s-%s" % [dims.y, locale])
					await suite._tap(shell._header.wallets[3])
					suite._check(shell._stat_popover._wallet_index == 3
						and shell._stat_popover._wallet_rows.values[1].text == (page.tr("purification.rate_hour") % shell._header._full_wallet_details[3]),
						"TH-B3: energy wallet popup uses hourly units.")
					_audit(suite, shell._stat_popover, "TH-B3 wallet %s %s" % [dims.y, locale])
					await suite._capture("th-b3-energy-wallet-%s-%s" % [dims.y, locale])
					await suite._tap(shell._stat_popover._close)
				if i == 3:
					# Restore the real snapshot after the detached purification fixture.
					shell._refresh()
					await suite._settle()
					suite._check(shell._singularity._phantoms._rate.text == shell._header._secondary[3].text,
						"TH-B3: Phantom and energy header match: %s vs %s." % [shell._singularity._phantoms._rate.text, shell._header._secondary[3].text])
					await suite._capture("th-b3-phantom-%s-%s" % [dims.y, locale])
			await suite._tap(shell._navigation.tabs[0])
			await suite._tap(shell._runes._orbit._buttons[0])
			_audit(suite, shell._dialog._dialog, "rune detail %s %s" % [locale, dims.y])
			await suite._tap(shell._dialog._dialog._close)
			await suite._tap(shell._runes._orbit._talent)
			_audit(suite, shell._talent, "talent %s %s" % [locale, dims.y])
			await suite._tap(shell._talent._close)
			await suite._tap(shell._navigation.tabs[2])
			await suite._tap(shell._singularity._tabs.buttons[0])
			await suite._tap(shell._singularity._milestones_button)
			_audit(suite, shell._dialog._dialog, "milestones %s %s" % [locale, dims.y])
			await suite._tap(shell._dialog._dialog._close)
			await suite._tap(shell._navigation.tabs[0])
			await suite._tap(shell._runes._orbit._core)
			_audit(suite, shell._dialog._dialog, "rebirth quote %s %s" % [locale, dims.y])
			await suite._tap(shell._dialog._dialog._close)
		shell._session.command("scenario", "ts10-transcendence")
		shell._session.command("essence", "9.9999e47")
		await suite._settle()
		await suite._tap(shell._navigation.tabs[2])
		await suite._tap(shell._singularity._tabs.buttons[0])
		await suite._tap(shell._singularity._action)
		suite._check(shell._dialog.is_open(), "Extreme breakthrough quote opened " + locale)
		if shell._dialog.is_open():
			_audit(suite, shell._dialog._dialog, "breakthrough quote " + locale)
			await suite._capture("extreme-breakthrough-" + locale)
			await suite._tap(shell._dialog._dialog._close)
		await suite._tap(shell._navigation.tabs[0])
		shell._session.command("scenario", "phantom-all")
		shell._session.command("cycle", "10")
		shell._session.command("essence", "9.9999e47")
		await suite._settle()
	suite._resize(Vector2i(360, 800))
	shell._set_language("vi")
	shell._session.command("scenario", "phantom-all")
	await suite._settle()


static func _audit(suite: RefCounted, scope: Control, context: String) -> void:
	for node: Node in scope.find_children("*", "Label", true, false):
		var label := node as Label
		if not label.is_visible_in_tree() or label.text.is_empty() or label.self_modulate.a < 0.05:
			continue
		var width := 0.0
		for line: String in label.tr(label.text).split("\n"):
			width = maxf(width, label.get_theme_font(&"font").get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size(&"font_size")).x)
		var fits := width <= label.size.x + 1.0
		var wraps := label.autowrap_mode != TextServer.AUTOWRAP_OFF and label.get_line_count() <= label.get_visible_line_count()
		if not fits and not wraps:
			suite._check(false, "EXTREME %s | %s | %s | %.1f/%.1f" % [context, label.get_parent().name, label.text, width, label.size.x])
