extends RefCounted

var _tree: SceneTree
var _shell: MainShell
var _game: GameManagerNode
var _failures := PackedStringArray()


func run(tree: SceneTree, directory: String) -> PackedStringArray:
	_tree = tree
	tree.root.size = Vector2i(360, 800)
	tree.root.content_scale_size = tree.root.size
	var catalog := ConfigService.new().load_catalog("res://data", true)
	var state := GameBootstrap.create_state(catalog)
	state.rebirth_count = 40
	state.awakening.ts = 9
	state.economy.essence = BigNumber.parse("1e285")
	for rune: RuneState in state.runes.values():
		rune.unlocked = true
		rune.ascension = 5
	state.runes.blood.mastery = BigNumber.parse("1280")
	var codec := SaveCodec.new(catalog, GameBootstrap.create_pricing(catalog))
	var file := FileAccess.open(directory.path_join(SaveService.MAIN), FileAccess.WRITE)
	file.store_string(codec.encode(state, int(Time.get_unix_time_from_system()) + 60, 0.125))
	file.close()
	if tree.change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene")) != OK:
		return ["Could not launch the main scene for AS-013."]
	await tree.scene_changed
	_game = tree.root.get_node("GameManager")
	_game.set_process(false)
	_shell = tree.current_scene.get_node("MainShell")
	_shell._set_language("vi")
	var tabs := _shell._shop._tabs
	_check(_shell._navigation.tabs.size() == 4 and tabs.buttons.size() == 4, "Talent is a Soul Hall subtab with four footer slots")
	_check(not _shell._runes._card._mastery.is_visible_in_tree() and not _shell._dialog._mastery.is_visible_in_tree(),
		"TS9 completely hides the Mastery entry and details")
	await _tap(_shell._navigation.tabs[2])
	await _tap(tabs.buttons[3])
	_check(tabs.requirement.visible and _shell.tr("awakening.unlock_cycle") % 10 in tabs.requirement.text,
		"TS9 Talent displays the real gate")
	await _capture("as013-talent-locked-vi")
	await _tap(_shell._navigation.tabs[0])
	# The fixture satisfies the normal TS10 Rebirth quote and opens the actual dialog.
	await _tap(_shell._runes._orbit._core)
	await _tap(_shell._dialog._dialog._confirm)
	_check(_game.snapshot().awakening.ts == 10 and _shell._runes._card._mastery.is_visible_in_tree(),
		"Rebirth confirm immediately exposes Tinh Thông")
	await _tap(_shell._runes._card._mastery)
	_check(_shell._dialog._mastery.is_visible_in_tree() and _shell._dialog._mastery._bonus.text.contains("+1%"),
		"Actual Rune detail action shows highest earned Mastery tier")
	await _capture("as013-mastery-vi")
	await _tap(_shell._dialog._mastery._close)
	await _tap(_shell._navigation.tabs[2])
	var talent := _shell._shop._talent
	_check(talent.is_visible_in_tree() and talent._tree._buttons.size() == 17
		and not talent._purchase.disabled, "Talent tree has seventeen visible nodes and the root is offered")
	await _capture("as013-talent-vi")
	await _tap(talent._tree._buttons.huyet_no)
	_check(talent._purchase.disabled and talent._purchase.text.contains(_shell.tr("talent.node.khoi_nguyen")),
		"Selecting a locked node displays the missing prerequisite")
	await _tap(talent._tree._buttons.khoi_nguyen)
	await _tap(talent._purchase)
	await _tap(talent._tree._buttons.huyet_no)
	_check(not talent._purchase.disabled and talent._points.text.contains("2/3"), "Root purchase spends one point and exposes first branch nodes")
	await _tap(talent._purchase)
	await _tap(talent._respec)
	await _tap(_shell._dialog._dialog._confirm)
	_check(talent._points.text.contains("3/3") and talent._respec.disabled, "Respec via confirm clears the live build")
	_tree.root.size = Vector2i(320, 568)
	_tree.root.content_scale_size = _tree.root.size
	_shell._set_language("en")
	await _tree.process_frame
	await _tree.process_frame
	_check(talent._points.text.begins_with("Talent Points") and tabs.buttons[3].accessibility_name == "Talent"
		and not tabs._pages[3].get_h_scroll_bar().visible, "English short portrait keeps its text-only subtab and fits horizontally")
	return _failures


func _tap(button: Button) -> void:
	var parent := button.get_parent()
	while parent != null:
		if parent is ScrollContainer:
			parent.ensure_control_visible(button)
		parent = parent.get_parent()
	await _tree.process_frame
	await _tree.process_frame
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = button.get_global_rect().get_center()
		_tree.root.push_input(event, true)
	await _tree.process_frame


func _capture(name: String) -> void:
	for flag: String in OS.get_cmdline_user_args():
		if flag.begins_with("--capture-as013-dir="):
			await RenderingServer.frame_post_draw
			var path := flag.trim_prefix("--capture-as013-dir=").path_join(name + ".png")
			_check(_tree.root.get_texture().get_image().save_png(path) == OK, "Write " + name)


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)
