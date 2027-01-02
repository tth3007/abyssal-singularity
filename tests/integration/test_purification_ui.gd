extends RefCounted


static func run(suite: RefCounted, page: SingularityScreen, shell: MainShell, active: GameManagerNode) -> void:
	suite._check(not page._tabs.buttons[1].disabled and page._tabs.buttons[2].disabled and page._tabs.buttons[3].disabled, "Purification opens after Breakthrough; Echoes remain sealed")
	await suite._tap(page._tabs.buttons[1])
	var tier := page._purification._rows["crystal"]
	suite._check(page._purification.visible and tier.quote.ok and tier.quote.cost == 1 and not tier.price.disabled,
		"Purification uses the live affordable quote")
	suite._check(page.size.x <= shell._scroll.size.x, "Narrow English Purification fits the body")
	suite._resize(Vector2i(360, 800))
	shell._set_language("vi")
	await suite._settle()
	await suite._capture("purification-vi")
	await suite._tap(tier.price)
	suite._check(active._state.purification.bought[3] == 1 and active._state.dark_matter == 9,
		"Purification tap executes the real atomic purchase")
	suite._check(page._purification._rows["star_realm"].price.disabled, "Unaffordable tier stays disabled")
	await suite._capture("purification-purchased-vi")
	var header := shell._header
	suite._check(header.wallets[3].visible and header._energy_rule.visible,
		"The shared energy wallet opens with Purification.")
	await suite._tap(header.wallets[3])
	suite._check(shell._stat_popover._wallet_index == 3
		and shell._stat_popover._wallet_rows.values[0].text == header._full_wallet_values[3]
		and shell._stat_popover._wallet_rows.values[1].text == shell.tr("purification.rate_hour") % header._full_wallet_details[3],
		"Energy wallet popup reflects the live balance and rate.")
	await suite._tap(shell._stat_popover._close)
	await suite._tap(shell._navigation.tabs[0])
	suite._check(header.wallets[3].visible and active.ui_snapshot("x1", "runes").has("energy_wallet"),
		"Energy wallet stays visible outside the Singularity page.")
	await suite._tap(shell._navigation.tabs[2])
	await suite._tap(page._tabs.buttons[0])

