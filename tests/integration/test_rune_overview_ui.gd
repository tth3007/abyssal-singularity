extends RefCounted
## Live purchase, modal selection, Ascension and buy-mode regression for the overview.
const SOUL_SHOP_UI_TEST := preload("res://tests/integration/test_soul_shop_ui.gd")
const LIVE_RESET_TOUCH := preload("res://tests/integration/test_live_reset_touch.gd")
var _driver: RefCounted
var _tree: SceneTree
var _shell: MainShell
var _game: GameManagerNode


func run(driver: RefCounted, tree: SceneTree, shell: MainShell, game: GameManagerNode) -> void:
	_driver = driver
	_tree = tree
	_shell = shell
	_game = game
	var runes := _shell._runes
	var card := runes._card
	_driver._check(runes._rows.size() == 10 and not card.is_visible_in_tree(), "All ten rows, detail hidden until selected.")
	_driver._check(runes._orbit._buttons.size() == 10 and runes.entries.all(
		func(entry: Dictionary) -> bool: return entry.icon != null
	), "All ten orbit buttons must use the approved textures.")
	_driver._check(runes._rows[0]._cycle_unlocked and not runes._rows[1]._cycle_unlocked,
		"Only open Runes display the compact cycle meter.")
	_driver._check(runes._rows[0].custom_minimum_size.y == 44 and runes._rows[0].action.size.y >= 44
		and runes._rows[0].detail.size.y >= 44,
		"Compact row preserves two 44 px touch targets.")
	_driver._check(runes._orbit_title.get_global_rect().position.x >= runes._overview.get_global_rect().position.x + 8,
		"Title stays inset from the frame.")
	_driver._check(RuneOverviewRow.HEADER_ICONS[0] == null and RuneOverviewRow.HEADER_ICONS[4] == null
		and RuneOverviewRow.HEADER_ICONS[3] == RuneOverviewRow.RATE,
		"Only the level, Ascension and production columns have header icons.")
	var old_viewport := _tree.root.size
	_tree.root.size = Vector2i(360, 800)
	_tree.root.content_scale_size = Vector2i(320, 568)
	_shell._apply_insets(Vector4.ZERO)
	runes._list_scroll.scroll_vertical = 0
	for frame: int in 4:
		await _tree.process_frame
	_driver._check(runes._list_scroll.get_global_rect().grow(0.5).encloses(runes._rows[4].get_global_rect()),
		"At 360x800 the fifth Rune row fits without scrolling: %s vs %s." % [runes._list_scroll.get_global_rect(), runes._rows[4].get_global_rect()])
	_tree.root.size = old_viewport
	_tree.root.content_scale_size = Vector2i(320, 568)
	await _tree.process_frame
	await _driver._drag_content()
	await _driver._click(runes._rows[0].detail)
	_driver._check(_shell._dialog._mode == "rune_detail" and card.entry.id == "blood", "List name opens exact Rune detail.")
	await _driver._click(_shell._dialog._dialog._close)
	for index: int in runes.entries.size():
		if _shell._dialog._mode == "rune_detail":
			await _driver._click(_shell._dialog._dialog._close)
		await _driver._click(runes._orbit._buttons[index])
		var id: String = runes.entries[index].id
		_driver._check(_shell._dialog._mode == "rune_detail" and card.is_visible_in_tree() and card.entry.id == id, "Orbit tap did not select %s." % id)
		if id == "flame":
			_driver._check(_shell._dialog._dialog._panel.size.y < 300.0 and _shell._dialog._dialog._panel.get_global_rect().encloses(card.get_global_rect()),
				"N4 first locked detail hugs its contents")
		if id != "blood":
			var previous: Dictionary = runes.entries[index - 1]
			var expected := _shell.tr("rune.requires_previous") % UiParts.rune_name(previous) if index > 1 else _shell.tr("rune.requires_format") % UiParts.localized_number(_game.ui_snapshot("x1", "runes").rune_actions[id].cost)
			_driver._check(card._action.disabled and card._status.text == expected,
				"Locked %s must show its actual prerequisite." % id)
	await _driver._click(_shell._dialog._dialog._close)
	await _driver._capture("runes-locked")
	await SOUL_SHOP_UI_TEST.check_locked_tabs(_driver, _shell)
	await _driver._click(_shell._navigation.tabs[0])
	await _driver._click(runes._orbit._buttons[0])
	_game._process(16.0)
	await _driver._click(card._action)
	await _driver._click(_shell._dialog._dialog._close)
	_driver._check(_game.snapshot().runes.blood.level == 2, "Buy x1 must buy the first Blood level.")
	_driver._fund("1e9")
	await _driver._click(runes._modes[1])
	await _driver._click(runes._rows[0].action)
	_driver._check(_game.snapshot().runes.blood.level == 12, "Buy x10 must buy ten levels.")
	await _driver._click(runes._modes[2])
	await _driver._click(runes._rows[0].action)
	_driver._check(_game.snapshot().runes.blood.level == 100, "Buy x100 must stop at the cap.")
	_driver._check(card._action.disabled and card._action.text == "MAX" and not card._ascend.disabled, "At the cap, only Ascension is enabled.")
	await _driver._capture("runes-maxed-ascend")
	_driver._check(runes._rows[0]._kind == "ascend" and runes._rows[0].action.text == _shell.tr("action.ascend"), "At cap the row turns into an Ascension action.")
	await _ascension(card)
	_driver._fund("1e12")
	await _driver._click(runes._modes[3])
	await _driver._click(runes._rows[0].action)
	_driver._check(_game.snapshot().runes.blood.level == 125, "MAX must buy to the next affordable cap.")


func _ascension(card: RuneCard) -> void:
	var modal := _shell._dialog
	var before := _game.snapshot()
	await _driver._click(_shell._runes._rows[0].action)
	_driver._check(modal._mode == "ascension", "A maxed Rune should open Ascension confirmation.")
	var rows := modal._dialog._table._rows
	_driver._check(rows[0] == [modal.tr("stat.level"), "100", "1", -1]
		and rows[1] == [modal.tr("stat.max_level"), "100", "125", 1],
		"Ascension compares the reset level and new cap from the staged command.")
	_driver._check_dialog()
	_driver._check(not modal._dialog._body.text.contains(_shell.tr("stat.mastery")), "Ascension hides Mastery copy.")
	await _driver._check_reset_portraits("ascension", ResetPreview.ASCEND_ICON,
		"comparison.ascension_title", UiParts.rune_name(card.entry))
	await _driver._capture("ascension")
	_tree.root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await _tree.process_frame
	_driver._check(not modal.is_open() and _game.snapshot() == before, "Android Back must dismiss without Ascending.")
	await _driver._click(_shell._runes._rows[0].action)
	await _driver._click(modal._dialog._cancel)
	_driver._check(not modal.is_open() and _game.snapshot() == before, "Cancel must leave the capped Rune as it was.")
	await _driver._click(_shell._runes._rows[0].action)
	await LIVE_RESET_TOUCH.verify(_driver, _tree, _game, modal._dialog, 3)
	modal._dialog.confirmed.emit()
	_driver._check(_game.snapshot().runes.blood.ascension == 1 and not modal.is_open(),
		"Confirm must commit Ascension exactly once.")
