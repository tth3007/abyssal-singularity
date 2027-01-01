extends RefCounted
## P6–P8 are owner-approved presentation changes. P4/P5 remain unchanged.

static func run(suite: RefCounted, shell: MainShell) -> void:
	var game := shell._game
	suite._resize(Vector2i(720, 1280))
	shell._set_language("vi")
	await suite._tap(shell._navigation.tabs[0])
	shell._session.command("scenario", "ts10-transcendence")
	shell._session.command("essence", "1e100")
	await suite._settle()
	var rebirth_tab := shell._navigation.tabs[1] as FooterTab
	var breakthrough_tab := shell._navigation.tabs[2] as FooterTab
	var talent := shell._runes._orbit._talent_dot
	suite._check(rebirth_tab._ready_dot.visible == (game.preview_rebirth().ok and not rebirth_tab.disabled)
		and breakthrough_tab._ready_dot.visible == (game.preview_breakthrough().ok and not breakthrough_tab.disabled)
		and talent.visible == (game.ui_snapshot("x1", "talent").talent.available > 0), "P6 badges use live readiness and Talent budget")
	suite._check(rebirth_tab.text.is_empty() and breakthrough_tab.text.is_empty() and shell._navigation.tabs[3].disabled, "P4/P5: keep locked and icon-only")
	await suite._capture("proposals-readiness-vi")
	# Back goes from an open dialog to the subpage, then to Ấn Đồ.
	var tree: SceneTree = shell.get_tree()
	await suite._tap(shell._navigation.tabs[2])
	suite._check(not tree.is_quit_on_go_back(), "P7 subpage blocks native auto-quit")
	await suite._tap(shell._singularity._milestones_button)
	suite._check(shell._dialog.is_open(), "P7 open milestone modal")
	tree.root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await suite._settle()
	suite._check(not shell._dialog.is_open() and shell._section == "singularity" and not tree.is_quit_on_go_back(), "P7 Back closes modal only")
	# Check the stat popover does not also navigate away.
	await suite._tap(shell._header._stats[0])
	tree.root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await suite._settle()
	suite._check(not shell._stat_popover.visible and shell._section == "singularity", "P7 Back closes stat popover only")
	tree.root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await suite._settle()
	suite._check(shell._section == "runes" and tree.is_quit_on_go_back(), "P7 second Back returns to Ấn Đồ; root exit restored")
	await suite._tap(shell._navigation.tabs[1])
	tree.root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await suite._settle()
	suite._check(shell._section == "runes", "P7 Back from Rebirth")
	await suite._tap(shell._runes._orbit._settings)
	tree.root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await suite._settle()
	suite._check(shell._section == "runes", "P7 Back from Settings")
	# P8 gutter clicks choose a single neighbouring control, keeping exact layout.
	var header_before := shell._header.get_global_rect()
	var targets := shell._header._touch_targets
	var verified := 0
	for button: Button in shell._header.wallets + shell._header._stats:
		if not button.visible:
			continue
		var rect := button.get_global_rect()
		suite._check(targets.target_at(rect.get_center()) == null, "P8 native actual button kept")
		var point := _edge(targets, button)
		if point == Vector2.INF:
			continue
		for pressed: bool in [true, false]:
			var event := InputEventMouseButton.new()
			event.button_index = MOUSE_BUTTON_LEFT
			event.pressed = pressed
			event.position = point
			tree.root.push_input(event, true)
		await suite._settle()
		suite._check(shell._stat_popover.visible and shell._stat_popover._anchor == button, "P8 expanded gutter opens exactly the matching wallet/stat")
		shell._stat_popover.dismiss(false)
		verified += 1
	suite._check(verified >= 3 and shell._header.get_global_rect() == header_before, "P8 multiple expanded targets without header resize")
	shell._session.command("reset", "confirmed")
	await suite._settle()
	suite._check(not rebirth_tab._ready_dot.visible and not breakthrough_tab._ready_dot.visible and not talent.visible, "P6 locked markers disappear after reset")
	suite._resize(Vector2i(360, 800))
	shell._session.command("scenario", "phantom-all")
	await suite._settle()


static func _edge(targets: HeaderTouchTargets, button: Button) -> Vector2:
	var rect := button.get_global_rect()
	for distance: float in [1.0, 2.0, 3.0, 4.0]:
		for point: Vector2 in [Vector2(rect.position.x - distance, rect.get_center().y), Vector2(rect.end.x + distance, rect.get_center().y),
				Vector2(rect.get_center().x, rect.position.y - distance), Vector2(rect.get_center().x, rect.end.y + distance)]:
			if targets.target_at(point) == button:
				return point
	return Vector2.INF
