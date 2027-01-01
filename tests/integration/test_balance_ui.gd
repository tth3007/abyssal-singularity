extends RefCounted
## Balance 1.0 UI assertions. Fixtures only; never simulate pacing.


static func after_breakthrough(suite: RefCounted, shell: MainShell) -> void:
	await suite._capture("as014-reset-en")
	var size_before := Vector2i(320, 568)
	suite._resize(Vector2i(360, 800))
	await suite._tap(shell._navigation.tabs[0])
	for locale: String in ["vi", "en"]:
		shell._set_language(locale)
		await suite._tap(shell._runes._orbit._core)
		var panel := shell._dialog._requirements
		var row: Dictionary = panel._milestone_rows.back()
		suite._check(shell._game.snapshot().singularity.count == 1 and shell._game.snapshot().awakening.ts == 0
			and row.key == "transcendence" and row.status.text == "✓"
			and panel._milestone_rows[0].status.text == tr_key(locale, "mastery.state.next"),
			"DP1 at cycle 0 retains Transcendence; TS1 stays next")
		await suite._capture("balance-dp1-rebirth-" + locale)
		await suite._tap(shell._dialog._dialog._close)
	suite._resize(size_before)
	shell._set_language("en")
	await suite._tap(shell._navigation.tabs[2])


static func tr_key(locale: String, key: String) -> String:
	# The current UI language has already been applied by MainShell.
	return String(TranslationServer.translate(key)) if TranslationServer.get_locale().begins_with(locale) else ""


static func run(suite: RefCounted, shell: MainShell) -> void:
	var game := shell._game
	suite._resize(Vector2i(360, 800))
	for locale: String in ["vi", "en"]:
		shell._set_language(locale)
		await suite._tap(shell._navigation.tabs[0])
		shell._session.command("scenario", "ten-runes")
		await suite._settle()
		var cap: int = game.ui_snapshot("x1", "runes").rune_actions.blood.rank_cap
		for kind: String in ["low", "ready", "max"]:
			var rank := cap if kind == "max" else 0
			var level := 1 if kind == "low" else game._purchases.level_cap(rank)
			suite._check(shell._session.command("rune", str(level), "blood", str(rank)).is_empty(), "Fixture rune rank " + kind)
			await suite._settle()
			await suite._tap(shell._runes._orbit._buttons[0])
			var card := shell._runes._card
			var row := shell._runes._rows[0]
			var quote: Dictionary = game.ui_snapshot("x1", "runes").rune_actions.blood
			suite._check(card._ascension.text == "%d/%d" % [rank, cap]
				and row._labels[1].text == card._ascension.text, "Rank limit in card and list")
			suite._check(card._ascend.disabled == (kind != "ready") and
				card._ascend.text == tr_key(locale, "rune.rank_maxed" if kind == "max" else "action.ascend"),
				"Three Ascension button states")
			suite._check(card._rank_reason.visible == (kind == "max"), "L1 rank limit reason visible on touch")
			if kind == "max":
				suite._check(card._rank_reason.text == RuneCard.rank_tooltip(quote) and UiParts.text_width(card._rank_reason, card._rank_reason.get_theme_font_size(&"font_size")) > 0, "L1 visible reason matches quote")
				suite._check(row.action.disabled and row.action.text == card._ascend.text
					and card._ascend.tooltip_text == RuneCard.rank_tooltip(quote)
					and row.action.tooltip_text == card._ascend.tooltip_text, "Max rank tooltip and disabled overview")
			await suite._capture("balance-rank-" + kind + "-" + locale)
			await suite._tap(shell._dialog._dialog._close)
		await suite._capture("balance-overview-" + locale)
		shell._session.command("rune", "1", "blood", str(cap + 1))
		await suite._settle()
		suite._check(shell._runes._rows[0]._labels[1].text == "%d/%d" % [cap + 1, cap], "Legacy rank above cap displayed unchanged")
		# The actual TS4 quote has five requirement rows; satisfy it using a
		# deterministic fixture and use actual quote reward/bands, never a UI formula.
		shell._session.command("scenario", "ts3-formation")
		shell._session.command("rune", "1", "all", "2")
		await suite._settle()
		await suite._tap(shell._runes._orbit._core)
		var quote := game.preview_rebirth()
		var panel := shell._dialog._requirements
		suite._check(quote.ok and quote.requirements.size() == 5 and panel._reward_breakdown.visible
			and panel._reward_breakdown.text.contains(str(quote.base_reward))
			and panel._reward.text.contains(UiParts.localized_number(quote.reward.serialize()))
			and panel._next_band.visible, "TS4 quote uses base, band, total, next band")
		await suite._capture("balance-ts4-" + locale)
		var summary := panel._reset_summary
		suite._check(summary.reset_labels.size() == 2 and summary.keep_labels.size() == 4
			and absf(summary.reset_column.size.x - summary.keep_column.size.x) <= 1.0
			and not summary.detail.visible, "Rebirth table: rows %s/%s, widths %s/%s" % [summary.reset_labels.size(), summary.keep_labels.size(), summary.reset_column.size.x, summary.keep_column.size.x])
		var before := game.snapshot()
		await suite._tap(summary.reset_column)
		suite._check(summary.detail.visible and summary.detail.text.contains(tr_key(locale, "reset.summary.runes"))
			and game.snapshot().awakening.ts == before.awakening.ts, "Tap shows localized information only")
		await suite._tap(summary.reset_column)
		suite._check(not summary.detail.visible, "Tap same icon closes detail")
		suite._resize(Vector2i(320, 568))
		await suite._settle()
		suite._check(shell._dialog._dialog._panel.get_global_rect().end.y <= 568
			and shell._dialog._dialog._scroll.get_v_scroll_bar().max_value >= shell._dialog._dialog._scroll.size.y,
			"TS4 short safe area")
		suite._resize(Vector2i(360, 800))
		await suite._tap(shell._dialog._dialog._close)
		# Allocate five valid nodes using the actual TS20 budget; DP1 drops the newest.
		shell._session.command("scenario", "ts10-transcendence")
		shell._session.command("cycle", "20")
		shell._session.command("essence", "1e100")
		for id: String in ["huyet_no", "cuong_nang", "thien_pha", "than_pha", "thoi_luu"]:
			var talent_quote := game.preview_talent("purchase", id)
			suite._check(game.confirm_talent(talent_quote).ok, "Valid talent fixture " + id)
		await suite._settle()
		await suite._tap(shell._runes._orbit._talent)
		suite._check(shell._talent._points_hint.visible and shell._talent._points.text.contains("0/"), "No-points hint and real budget")
		await suite._capture("balance-talent-empty-" + locale)
		for id: String in ["khac_an", "hu_khong_phap", "thien_luat", "thien_luat_vo_cuc"]:
			var node: Dictionary = game.ui_catalog().talents.nodes[id]
			var label := shell._talent._effect_text(id)
			suite._check(label.contains(UiParts.coefficient_number(node.value, true))
				and (node.condition == 0 or label.contains(UiParts.coefficient_number(node.value * node.condition, true))), "Precise Sáng Thế coefficient " + id)
		await suite._tap(shell._talent._close)
		await suite._tap(shell._navigation.tabs[1])
		await suite._tap(shell._awakening._subtabs.buttons[1])
		var pair_text := shell._awakening._resonance._rows["shadow_soul"]._effect.text
		suite._check(pair_text == tr_key(locale, "resonance.short.power_gain_multiplier") % UiParts.coefficient_number(6.0)
			and shell._awakening._resonance._rows["shadow_soul"].action.accessibility_description.contains(tr_key(locale, "resonance.effect.power_gain_multiplier") % UiParts.coefficient_number(6.0)),
			"Nguyệt–Nhật shows both runes' ×6 Power")
		await suite._tap(shell._awakening._subtabs.buttons[2])
		await suite._tap(shell._awakening._formation._selector)
		var bonus: Label = shell._dialog._selector._rows["ngung_hon"].bonus
		suite._check(bonus.text == tr_key(locale, "awakening.bonus.exponent") % UiParts.coefficient_number(0.008, true),
			"Ngưng Hồn shows precise +0.008 exponent")
		await suite._tap(shell._dialog._dialog._close)
		await suite._tap(shell._navigation.tabs[2])
		await suite._tap(shell._singularity._tabs.buttons[0])
		await suite._settle()
		var dp := game.preview_breakthrough()
		suite._check(dp.ok and not dp.talents_lost.is_empty()
			and shell._singularity._panel._summary.visible, "Actual breakthrough loss preview")
		await suite._capture("balance-breakthrough-" + locale)
		await suite._tap(shell._singularity._action)
		var confirm := shell._dialog._breakthrough_panel
		suite._check(confirm._summary.visible and dp.talents_lost.all(func(id: String) -> bool: return (confirm._reset_summary.reset_labels.has("lost_" + id)
				and confirm._reset_summary.reset_labels["lost_" + id].text == tr_key(locale, "talent.node." + id))),
			"Breakthrough popup includes reset/keep and all lost talent nodes")
		await suite._capture("balance-breakthrough-confirm-" + locale)
		var summary_dp := confirm._reset_summary
		suite._check(summary_dp.reset_labels.size() == 4 + dp.talents_lost.size() and summary_dp.keep_labels.size() == 7
			and absf(summary_dp.reset_column.size.x - summary_dp.keep_column.size.x) <= 1.0,
			"Breakthrough table: rows %s/%s, widths %s/%s" % [summary_dp.reset_labels.size(), summary_dp.keep_labels.size(), summary_dp.reset_column.size.x, summary_dp.keep_column.size.x])
		await suite._tap(summary_dp.reset_column)
		suite._check(summary_dp.detail.visible and dp.talents_lost.all(func(id: String) -> bool: return summary_dp.detail.text.contains(tr_key(locale, "talent.node." + id)))
			and summary_dp.keep_labels.has("talent_remaining"), "Exact talent loss in reset column and retained talent label")
		await suite._capture("balance-reset-detail-" + locale)
		await suite._tap(shell._dialog._dialog._close)
	shell._session.command("scenario", "phantom-all")
	await suite._tap(shell._navigation.tabs[0])
