extends RefCounted

var _failures := PackedStringArray()
var _tree: SceneTree
var _shell: MainShell


func run(driver: RefCounted, tree: SceneTree, shell: MainShell, game: GameManagerNode) -> PackedStringArray:
	_tree = tree
	_shell = shell
	var locale := TranslationServer.get_locale()
	var viewport := tree.root.size
	_check(shell._navigation.tabs.all(func(tab: Button) -> bool:
		return tab.visible and tab.text.is_empty() and tab.icon != null and not tab.accessibility_name.is_empty()
	), "First Rebirth must show four accessible icon-only tabs.")
	await _tap(shell._navigation.tabs[1])
	_check(shell._resonance.visible, "Touch must open Resonance after the first Rebirth.")
	var rows := shell._resonance._rows
	await _tap(rows.blood_flame.action)
	_check(game.snapshot().resonance_links == ["blood_flame"] and
		rows.blood_flame._status.text == shell.tr("resonance.dormant"), "A locked pair waits for its Runes.")
	await _tap(rows.frost_storm.action)
	_check(rows.time_void.action.disabled and not rows.time_void.action.tooltip_text.is_empty(),
		"A full set of links explains the disabled action.")
	await _tap(rows.blood_flame.action)
	_check(game.snapshot().resonance_links == ["frost_storm"], "Touch must disconnect a waiting link.")
	await _tap(shell._navigation.tabs[3])
	await _tap(shell._settings._motion)
	_check(game.snapshot().reduced_motion, "Touch must persist reduced motion.")
	await _tap(shell._navigation.tabs[0])
	driver._fund("1e13")
	for rune_id: String in ["flame", "frost", "storm"]:
		await _tap(shell._runes._orbit.get_node(rune_id) as Button)
		await _tap(shell._runes._card._action)
	await _tap(shell._navigation.tabs[1])
	await _tap(rows.blood_flame.action)
	_check(rows.frost_storm._status.text == shell.tr("resonance.active") and
		rows.blood_flame._status.text == shell.tr("resonance.active"),
		"Touch unlocks must bring both linked pairs online.")
	_check(rows.blood_flame._pulse == null and rows.blood_flame._line.scale == Vector2.ONE,
		"Reduced motion prevents decorative link motion.")
	await _portraits(driver)
	tree.root.size = viewport
	tree.root.content_scale_size = viewport
	shell._set_language(locale)
	return _failures


func _portraits(driver: RefCounted) -> void:
	var shell := _shell
	for locale: String in ["en", "vi"]:
		shell._set_language(locale)
		for viewport: Vector2i in [Vector2i(320, 568), Vector2i(360, 800), Vector2i(412, 915)]:
			_tree.root.size = viewport
			_tree.root.content_scale_size = viewport
			await _tap(shell._navigation.tabs[1])
			await _tree.process_frame
			var bounds := shell._content.get_global_rect().grow(1.0)
			for tab: Button in shell._navigation.tabs:
				_check(bounds.encloses(tab.get_global_rect()), "Footer clipped at %s (%s)." % [viewport, locale])
			for row: ResonancePairRow in shell._resonance._rows.values():
				var rect := row.get_global_rect().grow(1.0)
				_check(rect.position.x >= bounds.position.x - 1.0 and rect.end.x <= bounds.end.x + 1.0,
					"Resonance row clipped at %s (%s)." % [viewport, locale])
				_check(rect.encloses(row.action.get_global_rect()) and row.action.size.y >= 48,
					"Resonance action outside its touch area at %s (%s)." % [viewport, locale])
			var suffix := "%dx%d-%s" % [viewport.x, viewport.y, locale]
			await driver._capture("resonance-" + suffix)
			await _tap(shell._navigation.tabs[0])
			await _tap(shell._runes._orbit.get_node("blood") as Button)
			var mastery := shell._runes._card._mastery
			await _tree.process_frame
			await _tree.process_frame
			_check(shell._runes.get_global_rect().grow(1.0).encloses(mastery.get_global_rect()) and
				mastery._milestones[0].text.begins_with("✓"),
				"Mastery and its completed milestone must be readable at %s (%s)." % [viewport, locale])
			await driver._capture("mastery-" + suffix)
			print("Checked Resonance and Mastery at %s." % suffix)


func _tap(button: BaseButton) -> void:
	var scroll := _shell._scroll
	if scroll.is_ancestor_of(button):
		scroll.ensure_control_visible(button)
	await _tree.process_frame
	await _tree.process_frame
	var old_emulation := Input.emulate_mouse_from_touch
	Input.emulate_mouse_from_touch = true
	for pressed: bool in [true, false]:
		var event := InputEventScreenTouch.new()
		event.pressed = pressed
		event.position = button.get_global_rect().get_center()
		Input.parse_input_event(event)
		Input.flush_buffered_events()
	await _tree.process_frame
	Input.emulate_mouse_from_touch = old_emulation


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)
