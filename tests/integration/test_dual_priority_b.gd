extends RefCounted


static func run(suite: RefCounted, shell: MainShell) -> void:
	var game := shell._game
	var dialog := shell._dialog._dialog
	for locale: String in ["vi", "en"]:
		shell._set_language(locale)
		for scenario: String in ["ts10-transcendence", "dark-hall-ready", "convergence-ready"]:
			await suite._tap(shell._navigation.tabs[0])
			shell._session.command("scenario", scenario)
			shell._session.command("cycle", "10")
			shell._session.command("essence", "1e100")
			await suite._settle()
			await suite._tap(shell._navigation.tabs[2])
			await suite._tap(shell._singularity._tabs.buttons[0])
			var quote := game.preview_breakthrough()
			var comparison := shell._singularity._panel._comparison
			suite._check(comparison.visible and comparison.table._rows[0][1] == "×" + UiParts.coefficient_number(quote.now.income_factor)
				and comparison.table._rows[0][2] == "×" + UiParts.coefficient_number(quote.after.income_factor),
				"U3 permanent income is quote value")
			var rows := comparison.table._rows
			var threshold_count := rows.filter(func(row: Array) -> bool: return row[0] == TranslationServer.translate("singularity.gate_threshold")).size()
			suite._check(threshold_count == (0 if quote.is_final else 1), "U3 final removes nonexistent threshold")
			suite._check(rows.any(func(row: Array) -> bool: return (row[0] == TranslationServer.translate("singularity.first_rebirth_gate")
				and row[1] == UiParts.wallet_number(quote.now.rebirth_threshold) and row[2] == UiParts.wallet_number(quote.after.rebirth_threshold)
				and row.size() > 4 and row[4])), "U3 Rebirth gate is exact and adverse")
			for dimensions: Vector2i in [Vector2i(720, 1600), Vector2i(720, 1280)]:
				suite._resize(dimensions)
				await suite._settle()
				if dimensions.y == 1280:
					suite._check(shell._singularity._tabs._compact_icon.is_visible_in_tree() and shell._singularity._tabs._compact_icon.texture != null, "Compact Singularity retains icon")
				await suite._tap(shell._singularity._action)
				var panel := shell._dialog._breakthrough_panel
				suite._check(dialog.visible and panel._comparison.visible and shell.get_global_rect().encloses(dialog._panel.get_global_rect())
					and dialog._panel.get_global_rect().encloses(dialog._confirm.get_global_rect()), "U3 popup fits physical " + str(dimensions))
				await suite._capture("dual-b-dp%d-%d-%s" % [quote.count, dimensions.y, locale])
				await suite._tap(dialog._close)
		await suite._tap(shell._navigation.tabs[0])
		shell._session.command("scenario", "dark-hall-converged")
		await suite._settle()
		await suite._tap(shell._navigation.tabs[2])
		await suite._tap(shell._singularity._tabs.buttons[0])
		suite._check(not shell._singularity._panel._comparison.visible, "U3 no comparison after convergence")

	# N12: quote-driven action is still the same live button, positioned in the fixed footer.
	suite._resize(Vector2i(720, 1280))
	shell._set_language("vi")
	await suite._tap(shell._navigation.tabs[0])
	shell._session.command("scenario", "ts6-refinement")
	await suite._settle()
	await suite._tap(shell._navigation.tabs[1])
	await suite._tap(shell._awakening._subtabs.buttons[3])
	var refinement := shell._awakening._refinement
	suite._check(shell._refine_dock.visible and refinement.is_ancestor_of(shell._refine_dock)
		and refinement.get_global_rect().encloses(refinement._buy.get_global_rect())
		and shell._awakening.get_global_rect().encloses(refinement._buy.get_global_rect())
		and refinement._scroll.visible
		and refinement._buy.size.y >= 44 and shell._awakening._subtabs._compact_title.visible, "N12 pinned refinement and compact header")
	var tabs := shell._awakening._subtabs
	suite._check(tabs._compact_icon.is_visible_in_tree() and tabs._compact_icon.texture != null
		and absf((tabs._compact_icon.get_global_rect().position.x + tabs._compact_title.get_global_rect().end.x) * 0.5 - tabs._compact_heading.get_global_rect().get_center().x) <= 1.0, "N12 compact Rebirth retains centered original icon")
	await suite._capture("dual-b-refinement-short-vi")
	await suite._tap(shell._navigation.tabs[0])
	shell._session.command("scenario", "ts10-transcendence")
	await suite._settle()
	await suite._tap(shell._runes._orbit._talent)
	suite._check(shell._talent._purchase.get_parent() == shell._talent._dock and shell.get_global_rect().encloses(shell._talent._purchase.get_global_rect()), "N12 pinned Talent action")
	await suite._capture("dual-b-talent-short-vi")
	await suite._tap(shell._talent._close)

	# N10: timed informational failure does not push the Rune layout, save error persists.
	shell._session.command("reset", "confirmed")
	shell._session.command("essence", "0")
	await suite._settle()
	var placement := shell._runes.get_global_rect()
	var before := game.snapshot()
	suite._check(shell._runes._rows[0].action.disabled and shell._runes._rows[1].action.disabled, "Owner: insufficient Essence disables buy/unlock")
	await suite._tap(shell._runes._rows[0].action)
	shell._rune_action("flame", "unlock") # stale UI command still cannot purchase.
	await suite._settle()
	suite._check(not shell._banner.visible and game.snapshot() == before and shell._runes.get_global_rect() == placement, "Owner: no insufficient Essence toast or transaction")
	await suite._capture("dual-b-insufficient-vi")
	shell._show_notice("status.locked")
	await suite._settle()
	suite._check(shell._banner.visible and shell._notice_popup.key == "status.locked" and shell._notice_popup._timer.wait_time == 3.0, "N10 other errors still use compact 3s notice")
	suite._check(shell._notice_popup.get_global_rect().position.y >= shell._header.get_global_rect().end.y + 3.0
		and not shell._notice_popup.get_global_rect().intersects(shell._header.get_global_rect())
		and shell._notice_popup.size.y <= 36.0, "N10 compact toast never covers resource header")
	await suite._capture("dual-b-notice-vi")
	suite._resize(Vector2i(720, 1600))
	await suite._settle()
	suite._check(shell._notice_popup.get_global_rect().position.y >= shell._header.get_global_rect().end.y + 3.0
		and shell._notice_popup.size.y <= 36.0, "N10 compact toast follows header after resize")
	await suite._capture("dual-b-notice-tall-vi")
	shell._notice_popup._timer.timeout.emit()
	suite._check(not shell._banner.visible, "N10 temporary notice dismisses")
	shell._session.command("scenario", "ts1-resonance")
	await suite._settle()
	shell._show_notice("status.save_failed")
	await suite._tap(shell._navigation.tabs[1])
	suite._check(shell._banner.visible and shell._notice_popup.key == "status.save_failed", "N10 save error survives navigation")
	shell._buy_soul("multiplier")
	suite._check(not shell._banner.visible, "N10 verified save clears persistent notice")
	await suite._tap(shell._navigation.tabs[0])
	suite._resize(Vector2i(360, 800))
	shell._session.command("scenario", "phantom-all")
	await suite._settle()
