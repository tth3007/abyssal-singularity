extends RefCounted


static func run(suite: RefCounted, page: SingularityScreen, shell: MainShell, active: GameManagerNode) -> void:
	suite._check(not page._tabs.buttons[1].disabled and page._tabs.buttons[2].disabled and page._tabs.buttons[3].disabled, "Purification opens after Breakthrough; Echoes remain sealed")
	await suite._tap(page._tabs.buttons[1])
	var tier := page._purification._rows["star_realm"]
	suite._check(page._purification.visible and tier.quote.ok and tier.quote.cost == 1 and not tier.price.disabled,
		"Purification uses the live affordable quote")
	suite._check(page.size.x <= shell._scroll.size.x, "Narrow English Purification fits the body")
	suite._resize(Vector2i(360, 800))
	shell._set_language("vi")
	await suite._settle()
	await suite._capture("purification-vi")
	await suite._tap(tier.price)
	suite._check(active._state.purification.bought[0] == 1 and active._state.dark_matter == 4,
		"Purification tap executes the real atomic purchase")
	suite._check(page._purification._rows["crystal"].price.disabled, "Unaffordable tier stays disabled")
	await suite._capture("purification-purchased-vi")
	await suite._tap(page._tabs.buttons[0])

