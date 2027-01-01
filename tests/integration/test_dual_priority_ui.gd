extends RefCounted
## Use the real 320-wide device canvas and actual UI input/quotes.

static func run(suite: RefCounted, shell: MainShell) -> void:
	var game := shell._game
	suite._resize(Vector2i(720, 1600))
	shell._set_language("vi")
	await suite._tap(shell._navigation.tabs[0])
	shell._session.command("scenario", "phantom-ready")
	shell._session.command("cycle", "10")
	shell._session.command("essence", "1e64")
	suite._check(game.phantoms.purchase(game.phantoms.preview_purchase("rune")).ok, "N1 real Phantom purchase")
	await suite._settle()
	await suite._tap(shell._navigation.tabs[2])
	await suite._tap(shell._singularity._tabs.buttons[0])
	var prior_count: int = game.snapshot().singularity.count
	await suite._tap(shell._singularity._action)
	var original := shell._dialog._breakthrough_quote
	for i: int in 12:
		game._process(0.25)
	await suite._settle()
	suite._check(shell._dialog._breakthrough_quote.revision != original.revision
		and shell._dialog._breakthrough_quote.matches(game.preview_breakthrough()), "N1 actual live quote refreshed through automation")
	await suite._capture("dual-breakthrough-live-vi")
	await suite._tap(shell._dialog._dialog._confirm)
	suite._check(not shell._dialog.is_open() and game.snapshot().singularity.count == prior_count + 1,
		"N1 breakthrough confirms once")
	await suite._tap(shell._navigation.tabs[0])
	shell._session.command("essence", "1e65")
	var node := game.preview_talent("purchase", "huyet_no")
	suite._check(node.ok and game.confirm_talent(node).ok, "N1 valid owned talent")
	await suite._settle()
	await suite._tap(shell._runes._orbit._talent)
	await suite._tap(shell._talent._respec)
	var revision: int = shell._dialog._respec_quote.revision
	for i: int in 12:
		game._process(0.25)
	await suite._settle()
	suite._check(shell._dialog._respec_quote.revision != revision and shell._dialog._respec_quote.matches(game.preview_talent("respec")),
		"N1 respec quote refreshed through automation")
	await suite._tap(shell._dialog._dialog._confirm)
	suite._check(not shell._dialog.is_open() and game.ui_snapshot("x1", "talent").talent.owned.is_empty(),
		"N1 respec confirms once")
	await suite._tap(shell._talent._close)

	shell._session.command("scenario", "dark-hall-converged")
	await suite._settle()
	for dimensions: Vector2i in [Vector2i(720, 1600), Vector2i(720, 1280)]:
		suite._resize(dimensions)
		await suite._settle()
		suite._check(absf(shell.size.x - 320.0) <= 1.0, "K1 physical viewport maps to 320")
		for locale: String in ["vi", "en"]:
			shell._set_language(locale)
			var view := game.ui_snapshot("x1", "runes")
			for amount: String in ["42", "12350", "987650000"]:
				view.singularity.dark_matter = amount
				view.singularity.rate = 0.52
				var header := shell._header
				header.refresh(view, ResetPreview.rebirth_snapshot(game))
				await suite._settle()
				var label := header._amounts[2]
				suite._check(label.text == UiParts.wallet_number(BigNumber.parse(amount).serialize())
					and UiParts.text_width(label, label.get_theme_font_size(&"font_size")) <= label.size.x + 0.5,
					"N2 amount and suffix fit %s in %s at %s" % [label.text, locale, dimensions])
				var rate := header._secondary[2]
				suite._check(not rate.visible or UiParts.text_width(rate, rate.get_theme_font_size(&"font_size")) <= rate.size.x + 0.5,
					"N2 passive rate fits or is available in popover")
			await suite._capture("dual-wallet-%s-%s" % [dimensions.y, locale])
			var row := shell._runes._rows[0]
			for price: Array in [["1.0102e38", "UDc"], ["9.9999e47", "QaDc"]]:
				var quote: Dictionary = view.rune_actions.blood
				quote.cost = BigNumber.parse(price[0]).serialize()
				quote.maxed = false
				row.refresh(view)
				await suite._settle()
				var button := row.action
				var occupied := maxf(button.get_theme_stylebox(&"normal").get_minimum_size().x, button.get_theme_stylebox(&"disabled").get_minimum_size().x)
				if button.icon != null:
					occupied += button.get_theme_constant(&"icon_max_width") + button.get_theme_constant(&"h_separation")
				var width := button.get_theme_font(&"font").get_string_size(button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, button.get_theme_font_size(&"font_size")).x
				suite._check(button.text.ends_with(price[1]) and not button.tooltip_text.is_empty() and width + occupied <= button.size.x + 0.5,
					"N3 retains suffix %s: %s" % [price[1], button.text])
			await suite._capture("dual-price-%s-%s" % [dimensions.y, locale])
	suite._resize(Vector2i(360, 800))
	shell._set_language("vi")
	shell._session.command("scenario", "phantom-all")
	await suite._settle()
