extends RefCounted


static func run(suite: RefCounted, shell: MainShell) -> void:
	suite._resize(Vector2i(360, 800))
	shell._set_language("vi")
	await suite._tap(shell.find_child("GmEntry", true, false))
	await suite._tap(shell.page.tabs.buttons[0])
	await suite._tap(suite._find("dark-hall-ready"))
	var screen := shell._singularity
	await suite._tap(shell._navigation.tabs[2])
	await suite._tap(screen._tabs.buttons[2])
	var rows := screen._dark_hall._rows
	suite._check(screen._dark_hall.visible and rows["matter_reward"].quote.cost == 2
		and rows["convergence_yield"].price.disabled and screen._tabs.buttons[3].disabled, "Dark Hall gate, real quotes; Echoes sealed")
	await suite._capture("dark-hall-vi")
	var wallet := shell._game._state.dark_matter
	await suite._tap(rows["matter_reward"].price)
	suite._check(shell._game._state.dark_matter == wallet - 2 and shell._game._state.dark_hall_levels.matter_reward == 1,
		"Dark Hall purchase updates one wallet/rank")
	await suite._capture("dark-hall-purchased-vi")
	await suite._tap(shell._navigation.tabs[0])
	await suite._tap(shell.find_child("GmEntry", true, false))
	await suite._tap(shell.page.tabs.buttons[0])
	await suite._tap(suite._find("dark-hall-converged"))
	await suite._tap(shell._navigation.tabs[2])
	await suite._tap(screen._tabs.buttons[2])
	suite._check(not rows["convergence_yield"].price.disabled and rows["convergence_yield"].quote.cost == 5,
		"Convergence item unlocked")
	await suite._capture("dark-hall-converged-vi")
	suite._resize(Vector2i(320, 568))
	shell._set_language("en")
	await suite._settle()
	suite._check(screen.size.x <= shell._scroll.size.x and rows["convergence_yield"].price.size.y >= 44,
		"Narrow English Dark Hall fits")
	await suite._tap(shell._navigation.tabs[0])
