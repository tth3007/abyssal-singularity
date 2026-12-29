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
	await _header_help()
	await _wallet_help()


func _header_help() -> void:
	var header := _shell._header
	var popover := _shell._stat_popover
	for locale: String in ["en", "vi"]:
		_shell._set_language(locale)
		for index: int in header._stats.size():
			var button := header._stats[index]
			_driver._check(not button.text.begins_with("×") and not button.text.begins_with("^")
				and (index != 2 or button.text.ends_with("/s")), "Header shows an unprefixed value with the correct unit.")
			await _driver._click(button)
			_driver._check(popover.visible and popover._index == index, "Each stat opens its own explanation.")
			_driver._check(popover._example.text != "" and popover._formula.text == _shell.tr("stat.income_formula"),
				"Each explanation shows a worked example and the current formula.")
			if index == 0 and locale == "en":
				var mastery: Dictionary = _game.snapshot().runes.blood.mastery
				_game._process(1.0)
				_driver._check(popover.visible and _game.snapshot().runes.blood.mastery != mastery,
					"Production and hidden Mastery must advance while the stat explanation is open.")
			if index == 0 and locale == "vi":
				await _driver._capture("stat-popover")
			match index:
				0:
					await _driver._click(popover._close)
				1:
					await _driver._click(_shell._navigation.tabs[3])
					_driver._check(_shell._settings.visible, "Outside tap dismisses the tooltip and reaches Settings.")
					await _driver._click(_shell._navigation.tabs[0])
				2:
					_tree.root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
			_driver._check(not popover.visible and not _shell._dialog.is_open(), "Dismissal clears stat %d in %s immediately." % [index, locale])
			await _tree.process_frame


func _wallet_help() -> void:
	var header := _shell._header
	var popover := _shell._stat_popover
	for locale: String in ["en", "vi"]:
		_shell._set_language(locale)
		for index: int in header.wallets.size():
			var before := _game.snapshot()
			await _driver._click(header.wallets[index])
			_driver._check(popover.visible and popover._wallet_index == index
				and popover._wallet_rows.values[0].text == header.wallet_values[index]
				and popover._wallet_rows.values[1].text == (
					_shell.tr("header.income_format") % header.wallet_details[index] if index == 0 else header.wallet_details[index])
				and _game.snapshot() == before, "Wallet info uses current data without changing progress.")
			await _driver._capture("wallet-%d-%s" % [index, locale])
			if index == 1:
				await _driver._click(popover._wallet_rows.close)
			else:
				await _driver._click(popover._close)
			_driver._check(not popover.visible and header.wallets[index].has_focus(), "Wallet close restores focus.")
