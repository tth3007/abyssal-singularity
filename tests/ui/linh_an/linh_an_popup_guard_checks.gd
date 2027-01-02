extends RefCounted

## H4: actual touches on the same physical position across a modal close.
const MAIN: PackedScene = preload("res://scenes/main.tscn")


func _tap(tree: SceneTree, position: Vector2) -> void:
	var down := InputEventScreenTouch.new()
	down.index = 0
	down.position = position
	down.pressed = true
	Input.parse_input_event(down)
	Input.flush_buffered_events()
	await tree.process_frame
	var up := InputEventScreenTouch.new()
	up.index = 0
	up.position = position
	up.pressed = false
	Input.parse_input_event(up)
	Input.flush_buffered_events()
	await tree.process_frame
	await tree.process_frame


func _point(tree: SceneTree, button: Button) -> Vector2:
	return tree.root.get_stretch_transform() * button.get_global_rect().get_center()


func _button(panel: Control, value: String) -> Button:
	for child in panel.get_children():
		if child is Button and child.accessibility_name == value:
			return child
	return null


func _main(tree: SceneTree, save: SaveFixture) -> Node:
	var main := MAIN.instantiate()
	main.time_source = save.clock
	main.save_root = save.directory
	main.store_override = save.store
	tree.root.add_child(main)
	await tree.process_frame
	await tree.process_frame
	return main


func _open(v: LinhAnView, kind: String) -> Button:
	match kind:
		"exchange-close":
			v.open_exchange()
			return v._exchange._close
		"exchange-cross":
			v.open_exchange()
			return _button(v._exchange, "×")
		"cung-close":
			v.open_exchange()
			v._exchange.select_tab(1)
			return v._exchange._cung_close
		"cung-cross":
			v.open_exchange()
			v._exchange.select_tab(1)
			return _button(v._exchange, "×")
		"claim-close":
			v.open_claims()
			return v._claims._close
		"settings-close":
			v.open_settings()
			return _button(v._settings, "Đóng")
	return null


func run(tree: SceneTree, check: Callable) -> void:
	Input.emulate_touch_from_mouse = true
	Input.emulate_mouse_from_touch = true
	for dimensions: Vector2i in [Vector2i(720, 1280), Vector2i(720, 1600)]:
		tree.root.size = dimensions
		await tree.process_frame
		for opened in range(1, 10):
			for kind: String in ["exchange-close", "exchange-cross", "cung-close", "cung-cross", "claim-close", "settings-close"]:
				var save := SaveFixture.new()
				var initial := save.player()
				initial.essence = BigDecimal.parse("10000000000")
				for i in opened:
					initial.sigils[save.config.sigils[i].id].level = 20
				var label := "%s %s %d sigils" % [dimensions, kind, opened]
				check.call(save.seed_save(initial), "H4 seed " + label)
				var main := await _main(tree, save)
				var v: LinhAnView = main.view
				var button := _open(v, kind)
				await tree.process_frame
				check.call(button != null and button.is_visible_in_tree(), "H4 visible close " + label)
				if button == null:
					main.free()
					save.cleanup()
					continue
				var point := _point(tree, button)
				var data := save.bytes()
				var writes := save.store.writes
				await _tap(tree, point)
				check.call(not v._overlay.visible, "H4 first touch closes " + label)
				await _tap(tree, point)
				check.call(save.bytes() == data and save.store.writes == writes and not v._overlay.visible,
					"H4 second touch no save or reopen " + label)
				main.free()
				check.call(save.cleanup(), "H4 cleanup " + label)

		# Delayed purchase/open and Back remain usable, checked on both screen sizes.
		var save := SaveFixture.new()
		var initial := save.player()
		initial.essence = BigDecimal.parse("10000")
		check.call(save.seed_save(initial), "H4 seed intentional " + str(dimensions))
		var main := await _main(tree, save)
		var v: LinhAnView = main.view
		var close := _open(v, "exchange-close")
		await tree.process_frame
		await _tap(tree, _point(tree, close))
		OS.delay_msec(400)
		var buy: Button = v._rows[0]._button
		var quote: LinhAnQuote = main.session.quote("upgrade", "kim", 1)
		await _tap(tree, _point(tree, buy))
		check.call(save.committed().state.sigils.kim.level == 2 and
			save.committed().state.essence.compare(initial.essence.subtract(quote.cost)) == 0,
			"H4 delayed purchase works " + str(dimensions))
		await _tap(tree, _point(tree, v._wallet_grid))
		check.call(v._exchange.visible, "H4 delayed open works " + str(dimensions))
		v.handle_back()
		await _tap(tree, _point(tree, v._wallet_grid))
		check.call(v._exchange.visible, "H4 Back does not arm guard " + str(dimensions))
		v.handle_back()
		await _tap(tree, _point(tree, buy))
		check.call(save.committed().state.sigils.kim.level == 3, "H4 Back permits immediate purchase " + str(dimensions))
		main.free()
		check.call(save.cleanup(), "H4 intentional cleanup")


	# If a swallowed tap hits a locked row 200ms after closing, it must not
	# start the separate seal guard and extend the close guard to 550ms.
	tree.root.size = Vector2i(720, 1280)
	await tree.process_frame
	var save := SaveFixture.new()
	var initial := save.player()
	initial.essence = BigDecimal.parse("100000000")
	for i in range(4):
		initial.sigils[save.config.sigils[i].id].level = 20
	check.call(save.seed_save(initial), "H4 seed close over unlock")
	var main := await _main(tree, save)
	var v: LinhAnView = main.view
	var close := _open(v, "exchange-close")
	await tree.process_frame
	var point := _point(tree, close)
	await _tap(tree, point)
	var after_close := Time.get_ticks_msec()
	OS.delay_msec(170)
	await _tap(tree, point)
	check.call(save.committed().state.broken_seals == 0 and v._rows[4]._next_tap == 0,
		"H4 swallowed tap does not arm underlying seal guard")
	OS.delay_msec(maxi(0, 410 - (Time.get_ticks_msec() - after_close)))
	await _tap(tree, _point(tree, v._rows[4]._button))
	check.call(save.committed().state.broken_seals == 1, "H4 intentional unlock after close guard works")
	main.free()
	check.call(save.cleanup(), "H4 unlock guard cleanup")
