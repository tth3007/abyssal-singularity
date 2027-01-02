extends SceneTree

## Standalone R6 check; does not alter tests/run.gd while R4 is in progress.
const VIEW: PackedScene = preload("res://scenes/ui/linh_an/linh_an_view.tscn")
var failures := 0
var checks := 0
var exits := 0
var fixture: LinhAnUIFixture
var view: LinhAnView


func _initialize() -> void:
	call_deferred("_run")


func check(value: bool, description: String) -> void:
	checks += 1
	if not value:
		failures += 1
		print("FAIL: ", description)


func _run() -> void:
	root.content_scale_size = Vector2i(320, 568)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(720, 1600)
	fixture = LinhAnUIFixture.new()
	fixture.sample()
	view = VIEW.instantiate() as LinhAnView
	root.add_child(view)
	view.bind(fixture.adapter())
	view.exit_requested.connect(func() -> void: exits += 1)
	await process_frame
	await process_frame
	check(view._rows.size() == 9, "all nine rows")
	check(view._count.text == "Linh Ấn (4/9)", "live unlock count")
	check(view._rows[1]._button.get_node("Visual/Text").text == "Thăng Hoa", "ascension CTA")
	check(view._rows[1]._button.disabled, "ascension missing funds")
	check(view._rows[4]._button.get_node("Visual/Text").text == "Phá phong", "next seal CTA (HD4)")
	check(not view._rows[4]._button.disabled, "3420 covers first Thổ seal (§1.10)")
	fixture.game.state.essence = BigDecimal.parse("2159")
	view.refresh(true)
	check(view._rows[4]._button.disabled, "next unlock missing funds")
	fixture.game.state.essence = BigDecimal.parse("3420")
	view.refresh(true)
	check(view._rows[5]._seal.visible and not view._rows[5]._button.visible, "later locked")
	check(view._rows[4]._seal.visible and view._rows[4]._stages[0].kind == LinhAnStamp.Kind.CURRENT, "next seal locked, first gold")
	check(view._claim_dot.visible, "earned milestone gold dot")
	check(view._claim_open.size.x >= 44 and view._claim_open.size.y >= 44, "claim launcher hitbox")
	for row in view._rows:
		check(row._level.position.x == view._rows[0]._level.position.x and row._asc_icon.position.x == view._rows[0]._asc_icon.position.x, "fixed grid " + row.definition.id)
	view.open_claims()
	await process_frame
	check(view._claims.visible and not view._claims._claim.disabled, "popup target ready")
	var shown := view._claim_quote.sigil_id
	view._claims._tiles[2].pressed.emit()
	check(view._claim_quote.sigil_id == shown and view._claims._selected == 2, "browse read-only, target stays")
	_check_labels(view)
	view.handle_back()
	check(not view._claims.visible, "Back closes milestones")
	check(view._wallet_amounts[4].text == "—", "locked wallet")
	_check_labels(view)
	var count := fixture.quote_calls
	view.refresh()
	fixture.game.state.sigils["kim"].phase_units += 1
	view.refresh()
	check(fixture.quote_calls == count, "no quote recomputation on phase-only changes")
	check(view._rows[0]._fill.size.x > 95.0, "phase progress updated")
	check(view._rows[0]._production.text == "+285 / 6,7 giây"
		and view._rows[1]._production.text == "+210 / 20 giây", "Qt and effective cycle duration")
	fixture.game.set_focus("moc")
	view.refresh()
	check(view._rows[0]._production.text == "+285 / 10 giây"
		and view._rows[1]._production.text == "+210 / 13,3 giây", "focus refreshes existing rows")
	fixture.game.set_focus("kim")
	view.refresh()
	view.open_exchange()
	await process_frame
	check(view._exchange.visible and view._overlay.visible, "exchange visible")
	check(not view._exchange._rows[0]._convert.disabled, "can exchange surplus")
	check(view._exchange._rows[1]._convert.disabled, "reserve shortage cannot convert")
	check(view._exchange._rows[1]._reserve.text == "860/2,1K", "exact reserve from quote")
	_check_labels(view)
	var expectation := fixture.game.quote_exchange("kim")
	var before := fixture.game.state.essence
	view._exchange._rows[0]._convert.pressed.emit()
	check(fixture.game.state.essence.compare(before.add(expectation.gain)) == 0, "exchange dispatch matches quote")
	view._exchange._modes[0].pressed.emit()
	check(fixture.game.state.percent == 25, "set exchange percent")
	view._exchange._keep.pressed.emit()
	check(not fixture.game.state.keep, "toggle keep")
	view.handle_back()
	check(not view._exchange.visible and exits == 0, "back closes exchange only")
	view.open_settings()
	view.handle_back()
	check(not view._settings.visible and exits == 0, "back closes settings only")
	view.set_blocking_overlay(true)
	view.handle_back()
	check(view._overlay.visible and exits == 0, "back blocked loading/offline")
	view.open_exchange()
	check(not view._exchange.visible, "no popup while blocked")
	view.set_blocking_overlay(false)
	view.handle_back()
	check(exits == 1, "back requests exit only on main")
	fixture.game.state.essence = BigDecimal.new()
	view._mode_buttons[3].pressed.emit()
	check(fixture.mode == LinhAnState.BUY_MAX, "MAX selection")
	check(view._rows[0]._button.disabled and view._rows[0]._button.get_node("Visual/Text").text != "0", "zero affordable MAX shows 1-level quote")
	fixture.game.state.essence = BigDecimal.parse("99999999999999999999999")
	view.refresh(true)
	var buy_quote := fixture.game.quote_upgrade("hoa", fixture.mode)
	var level_before := fixture.game.state.sigils["hoa"].level
	view._rows[3]._button.pressed.emit()
	check(fixture.game.state.sigils["hoa"].level == level_before + buy_quote.levels, "upgrade dispatch matches quote")
	check(fixture.game.state.sigils["hoa"].level <= fixture.game.state.sigils["hoa"].cap(), "MAX does not ascend")
	fixture.game.state.sigils["moc"].stones = BigDecimal.parse("100000")
	fixture.game.state.sigils["hoa"].stones = BigDecimal.parse("100000")
	view.refresh(true)
	var ascend_quote := fixture.game.quote_ascension("moc")
	var before_asc := fixture.game.state.sigils["moc"].ascensions
	check(ascend_quote != null and ascend_quote.can_apply, "ascension offered when funds valid")
	view._rows[1]._button.pressed.emit()
	check(fixture.game.state.sigils["moc"].ascensions == before_asc + 1, "ascend dispatch")
	for id: String in ["kim", "moc", "thuy", "hoa"]:
		fixture.game.state.sigils[id].stones = BigDecimal.parse("100000")
	view.refresh(true)
	check(not view._rows[4]._button.disabled, "next unlock ready")
	for seal in [1, 2]:
		view._rows[4]._button.pressed.emit()
		check(fixture.game.state.broken_seals == seal and fixture.game.state.sigils.tho.level == 0,
			"one unlock dispatch per seal")
		view._rows[4]._button.pressed.emit()
		check(fixture.game.state.broken_seals == seal, "H2 rapid tap cannot pay next seal")
		OS.delay_msec(370)
	check(view._rows[4]._button.get_node("Visual/Text").text == "Mở Ấn", "third seal CTA")
	view._rows[4]._button.pressed.emit()
	check(fixture.game.state.sigils["tho"].level == 1, "unlock dispatch")
	view.open_exchange()
	var all_quote := fixture.game.quote_exchange_all()
	before = fixture.game.state.essence
	view._exchange._all.pressed.emit()
	check(fixture.game.state.essence.compare(before.add(all_quote.gain)) == 0, "exchange all dispatch exact")
	view.close_popup()
	fixture.large()
	view.refresh(true)
	check(view._essence.text.contains("e"), "very large value compact exact-string format")
	check(view._count.text == "Linh Ấn (9/9)", "nine open")
	for row in view._rows:
		check(row._button.disabled and row._button.get_node("Visual/Text").text == "Tối đa", "max asc cap " + row.definition.id)
	_check_labels(view)
	for sigil in fixture.game.state.sigils.values():
		sigil.claimed = 6
	view.refresh(true)
	check(not view._claim_dot.visible, "all 54 claimed no gold dot")
	view.open_claims()
	check(view._claims._total.text == "54/54" and not view._claims._claim.visible, "all 54 view remains readable")
	_check_labels(view)
	view.close_popup()
	view.open_exchange()
	await process_frame
	root.size = Vector2i(720, 1280)
	await process_frame
	await process_frame
	print("Short dimensions: root=", root.size, " view=", view.size, " table=", view._exchange._table.size, " max=", view._exchange._table.get_v_scroll_bar().max_value)
	check(view._exchange._table.get_v_scroll_bar().max_value > view._exchange._table.size.y, "exchange scroll nine rows on short screen")
	check(view._footer.position.y > view._body.position.y + view._body.size.y, "footer fixed and outside body")
	check(view._exchange._all.position.y + view._exchange._all.size.y <= view._exchange.size.y, "convert all pinned within short modal")
	check(view._exchange._close.size.y >= 44, "close touch target")
	_check_labels(view)
	check(LinhAnUISkin.format_decimal("0.5") == "0,5", "decimal fraction preserved")
	check(LinhAnUISkin.format_decimal("3420") == "3,42K", "decimal string compact")
	check(LinhAnUISkin.format_decimal("2969", true) == "2,97K", "required 2969 rounds ceil")
	check(LinhAnUISkin.format_decimal("2969") == "2,96K", "owned 2969 rounds floor")
	check(LinhAnUISkin.format_decimal("999999", true) == "1M", "ceil promotes suffix")
	check(LinhAnUISkin.format_decimal("999999") == "999,99K", "floor retains suffix")
	check(LinhAnUISkin.format_decimal("1000.5", true) == "1,01K", "fractional remainder ceil")
	check(LinhAnUISkin.format_decimal("10000000000000000000000000000000000000001", true) == "1,01e40", "wide ceil exact")
	await _test_real_touch()
	view.free()
	await _touch_seal()
	await _test_open_rapid_tap()
	await _test_ascension_guard()
	await _test_ct4_main()
	await preload("res://tests/ui/linh_an/linh_an_popup_guard_checks.gd").new().run(self, check)
	await preload("res://tests/ui/linh_an/linh_an_offline_guard_checks.gd").new().run(self, check)
	await _test_claim_main()
	await preload("res://tests/ui/linh_an/linh_an_lifecycle_checks.gd").new().run(self, check)
	print("R6 standalone UI: %d/%d" % [checks - failures, checks])
	quit(0 if failures == 0 else 1)


func _check_labels(node: Node) -> void:
	if node is Label and node.is_visible_in_tree() and not node.text.is_empty():
		var font: Font = node.get_theme_font("font")
		var font_size: int = node.get_theme_font_size("font_size")
		var width := font.get_string_size(node.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		check(width <= node.size.x + 0.5, "visible label fits: " + node.text + " (" + str(width) + "/" + str(node.size.x) + ")")
	for child in node.get_children():
		_check_labels(child)


## Real screen touch/mouse input through Godot's event pipeline, not signal emission.
func _gesture(button: Button, drag: float) -> void:
	var transform_ := root.get_stretch_transform()
	var origin := transform_ * (button.get_global_rect().get_center())
	var end := origin
	var touch := InputEventScreenTouch.new()
	touch.index = 0
	touch.position = origin
	touch.pressed = true
	Input.parse_input_event(touch)
	Input.flush_buffered_events()
	await process_frame
	if drag > 0:
		for i in range(1, 4):
			var current := origin - Vector2(0, drag * transform_.y.y * i / 3.0)
			var moved := InputEventScreenDrag.new()
			moved.index = 0
			moved.position = current
			moved.relative = current - end
			moved.velocity = Vector2(0, -300)
			Input.parse_input_event(moved)
			Input.flush_buffered_events()
			end = current
			await process_frame
	var release := InputEventScreenTouch.new()
	release.index = 0
	release.position = end
	release.pressed = false
	Input.parse_input_event(release)
	Input.flush_buffered_events()
	await process_frame
	await process_frame


func _test_real_touch() -> void:
	view.close_popup()
	Input.emulate_touch_from_mouse = true
	Input.emulate_mouse_from_touch = true
	fixture.mode = 1
	fixture.game.state.essence = BigDecimal.parse("99999999999999999999")
	for definition in fixture.config.sigils:
		var row := fixture.game.state.sigils[definition.id]
		row.level = 1
		row.claimed = 0
		row.ascensions = 0
		row.stones = BigDecimal.parse("1000000")
		row.phase_units = 0
	view.refresh(true)
	await process_frame
	await process_frame
	var target := view._rows[2]._button
	for drag: float in [12.0, 20.0, 100.0]:
		view._scroll.scroll_vertical = 0
		await process_frame
		var intents_before := fixture.intents
		await _gesture(target, drag)
		check(view._scroll.scroll_vertical > 0, "real main swipe %d scrolls" % drag)
		check(fixture.intents == intents_before, "real main swipe %d no purchase" % drag)
	view._scroll.scroll_vertical = 0
	await process_frame
	var intents_before := fixture.intents
	await _gesture(target, 0)
	check(fixture.intents == intents_before + 1, "real main tap purchases once")
	view.open_exchange()
	await process_frame
	await process_frame
	var convert := view._exchange._rows[3]._convert
	for drag: float in [12.0, 20.0, 100.0]:
		view._exchange._table.scroll_vertical = 0
		await process_frame
		intents_before = fixture.intents
		await _gesture(convert, drag)
		check(view._exchange._table.scroll_vertical > 0, "real exchange swipe %d scrolls" % drag)
		check(fixture.intents == intents_before, "real exchange swipe %d no conversion" % drag)
	view._exchange._table.scroll_vertical = 0
	await process_frame
	intents_before = fixture.intents
	await _gesture(convert, 0)
	check(fixture.intents == intents_before + 1, "real exchange tap converts once")
	# Force a stale underlying focus to reproduce F3; modal guard must reject.
	target.grab_focus()
	var enter := InputEventKey.new()
	enter.keycode = KEY_ENTER
	enter.pressed = true
	intents_before = fixture.intents
	Input.parse_input_event(enter)
	Input.flush_buffered_events()
	await process_frame
	enter.pressed = false
	Input.parse_input_event(enter)
	Input.flush_buffered_events()
	await process_frame
	check(fixture.intents == intents_before, "Enter cannot buy behind exchange modal")
	view.close_popup()


## Existing R6 action through Main, including the adapter and the real store.
func _touch_seal() -> void:
	var save := SaveFixture.new()
	var main := preload("res://scenes/main.tscn").instantiate()
	main.time_source = save.clock
	main.save_root = save.directory
	main.store_override = save.store
	root.add_child(main)
	await process_frame
	await process_frame
	var button: Button = main.view._rows[1]._button
	await _gesture(button, 20)
	check(save.committed().state.broken_seals == 0, "drag across unlock does not pay")
	main.view._scroll.scroll_vertical = 0
	await process_frame
	await _gesture(button, 0)
	await _gesture(button, 0)
	var state := save.committed().state
	check(state.broken_seals == 1 and state.essence.serialize() == "2"
		and state.sigils.moc.level == 0 and button.disabled, "two taps with funds for one seal")
	main.free()
	check(save.cleanup(), "clean seal fixture")


## Actual touch, durable session, multiple ready goals and blocked double-tap.
func _test_claim_main() -> void:
	var save := SaveFixture.new()
	var initial := save.player()
	initial.sigils.kim.level = 50
	initial.essence = BigDecimal.parse("1000")
	check(save.seed_save(initial), "seed claim Main")
	var main := preload("res://scenes/main.tscn").instantiate()
	main.time_source = save.clock
	main.save_root = save.directory
	main.store_override = save.store
	root.add_child(main)
	await process_frame
	await process_frame
	check(main.view._claim_dot.visible, "real Main earned dot")
	await _gesture(main.view._claim_open, 0)
	check(main.view._claims.visible, "actual open milestone popup")
	var claim_button: Button = main.view._claims._claim
	await _gesture(claim_button, 0)
	await _gesture(claim_button, 0)
	check(save.committed().state.sigils.kim.claimed == 1 and
		save.committed().state.sigils.kim.stones.serialize() == "10", "H2 double claim only one durable reward")
	OS.delay_msec(370)
	await _gesture(claim_button, 0)
	check(save.committed().state.sigils.kim.claimed == 2 and
		save.committed().state.sigils.kim.stones.serialize() == "110", "next ready milestone after guard")
	OS.delay_msec(370)
	save.store.fault = "write"
	await _gesture(claim_button, 0)
	check(save.committed().state.sigils.kim.claimed == 2 and main.view._claim_dot.visible, "failed save keeps reward pending")
	save.store.fault = ""
	OS.delay_msec(370)
	await _gesture(claim_button, 0)
	check(save.committed().state.sigils.kim.claimed == 3 and
		save.committed().state.sigils.kim.stones.serialize() == "710", "retry earns once")
	check(not main.view._claim_dot.visible, "no ready milestone after claims")
	main.view.handle_back()
	check(not main.view._claims.visible, "main Back closes popup")
	# Two *funded* seal stages must also require separate non-rapid taps.
	var unlock_button: Button = main.view._rows[1]._button
	main.view._scroll.scroll_vertical = 0
	await process_frame
	await _gesture(unlock_button, 0)
	await _gesture(unlock_button, 0)
	check(save.committed().state.broken_seals == 1, "H2 funded rapid double seal pays once")
	OS.delay_msec(370)
	await _gesture(unlock_button, 0)
	check(save.committed().state.broken_seals == 2, "next seal after guard")
	main.free()
	check(save.cleanup(), "clean milestone fixture")


## H2b: a paid final seal changes the same button's action from unlock to upgrade.
func _test_open_rapid_tap() -> void:
	for mode: int in LinhAnState.BUY_MODES:
		var save := SaveFixture.new()
		var initial := save.player()
		initial.broken_seals = 2
		initial.essence = BigDecimal.parse("1000" if mode != 100 else "100000")
		initial.sigils.kim.stones = BigDecimal.parse("50")
		initial.buy_mode = mode
		check(save.seed_save(initial), "H2b seed funded final seal mode %s" % mode)
		var main := preload("res://scenes/main.tscn").instantiate()
		main.time_source = save.clock
		main.save_root = save.directory
		main.store_override = save.store
		root.add_child(main)
		await process_frame
		await process_frame
		var button: Button = main.view._rows[1]._button
		await _gesture(button, 0)
		var opened := save.committed().state
		var balance := opened.essence
		var expected := initial.essence.subtract(BigDecimal.parse("20"))
		check(opened.sigils.moc.level == 1 and opened.broken_seals == 0 and
			balance.compare(expected) == 0 and opened.sigils.kim.stones.serialize() == "40",
			"H2b only final seal paid mode %s" % mode)
		var quote: LinhAnQuote = main.session.quote("upgrade", "moc", mode)
		check(quote != null and quote.can_apply and not button.disabled,
			"H2b next upgrade is affordable mode %s" % mode)
		var paid_bytes := save.bytes()
		var paid_writes := save.store.writes
		await _gesture(button, 0)
		var after_double := save.committed().state
		check(after_double.sigils.moc.level == 1 and after_double.essence.compare(balance) == 0 and
			save.bytes() == paid_bytes and save.store.writes == paid_writes,
			"H2b rapid second touch cannot buy or save mode %s" % mode)
		OS.delay_msec(400)
		await _gesture(button, 0)
		var after_wait := save.committed().state
		check(after_wait.sigils.moc.level == 1 + quote.levels and
			after_wait.essence.compare(balance.subtract(quote.cost)) == 0,
			"H2b intentional touch after guard buys exact quote mode %s" % mode)
		main.free()
		check(save.cleanup(), "H2b clean fixture mode %s" % mode)

	# Rapid upgrade clicks on an already-open sigil are not rate limited.
	var save := SaveFixture.new()
	var initial := save.player()
	initial.essence = BigDecimal.parse("1000")
	check(save.seed_save(initial), "H2b seed pre-opened upgrade")
	var main := preload("res://scenes/main.tscn").instantiate()
	main.time_source = save.clock
	main.save_root = save.directory
	main.store_override = save.store
	root.add_child(main)
	await process_frame
	await process_frame
	var button: Button = main.view._rows[0]._button
	var expected := initial.essence
	for level in range(2, 5):
		var quote: LinhAnQuote = main.session.quote("upgrade", "kim", 1)
		expected = expected.subtract(quote.cost)
		await _gesture(button, 0)
		var committed := save.committed().state
		check(committed.sigils.kim.level == level and committed.essence.compare(expected) == 0,
			"H2b ordinary rapid upgrade remains responsive level %d" % level)
	main.free()
	check(save.cleanup(), "H2b clean ordinary upgrade fixture")


## Both CTA transitions around ascension; all purchase modes can afford both actions.
func _test_ascension_guard() -> void:
	for mode: int in LinhAnState.BUY_MODES:
		for start: int in [49, 50]:
			var save := SaveFixture.new()
			var initial := save.player()
			initial.sigils.kim.level = start
			initial.sigils.kim.stones = BigDecimal.parse("5000")
			initial.essence = BigDecimal.parse("500000")
			initial.buy_mode = mode
			check(save.seed_save(initial), "H3 seed mode %d level %d" % [mode, start])
			var main := preload("res://scenes/main.tscn").instantiate()
			main.time_source = save.clock
			main.save_root = save.directory
			main.store_override = save.store
			root.add_child(main)
			await process_frame
			await process_frame
			var button: Button = main.view._rows[0]._button
			var first_action := "upgrade" if start == 49 else "ascend"
			var next_action := "ascend" if start == 49 else "upgrade"
			var first: LinhAnQuote = main.session.quote(first_action, "kim", mode)
			check(first.can_apply and not button.disabled, "H3 funded first action")
			await _gesture(button, 0)
			var paid := save.committed().state
			check(paid.sigils.kim.level == 50 and paid.sigils.kim.ascensions == (0 if start == 49 else 1) and
				paid.essence.compare(initial.essence.subtract(first.cost)) == 0, "H3 first action exact")
			var second: LinhAnQuote = main.session.quote(next_action, "kim", mode)
			check(second != null and second.can_apply and not button.disabled, "H3 second action funded")
			var data := save.bytes()
			var writes := save.store.writes
			await _gesture(button, 0)
			check(save.bytes() == data and save.store.writes == writes, "H3 rapid second action blocked mode %d level %d" % [mode, start])
			OS.delay_msec(400)
			await _gesture(button, 0)
			var after := save.committed().state
			check(after.essence.compare(paid.essence.subtract(second.cost)) == 0 and
				after.sigils.kim.level == 50 + second.levels and after.sigils.kim.ascensions == 1,
				"H3 delayed intentional second action exact")
			main.free()
			check(save.cleanup(), "H3 clean fixture")


func _test_ct4_main() -> void:
	var save := SaveFixture.new()
	var initial := save.player()
	initial.essence = BigDecimal.parse("100000")
	initial.sigils.kim.level = 49
	initial.sigils.kim.phase_units = 100
	for id: String in ["moc", "thuy"]:
		initial.sigils[id].level = 50
		initial.sigils[id].phase_units = 200
	check(save.seed_save(initial), "CT4 seed three unlocked")
	var main := preload("res://scenes/main.tscn").instantiate()
	main.time_source = save.clock
	main.save_root = save.directory
	main.store_override = save.store
	root.add_child(main)
	await process_frame
	await process_frame
	var v: LinhAnView = main.view
	check(v._rows[0]._focus_ring.visible and v._rows[0]._focus_caption.visible, "CT4 default Kim marker")
	check(v._rows[1]._focus_button.size.x >= 44 and v._rows[1]._focus_button.size.y >= 44, "CT4 focus target 44")
	check(not v._rows[3]._focus_button.visible and v._rows[3]._seal.visible, "CT4 locked focus excluded")
	var bytes_before := save.bytes()
	await _gesture(v._rows[3]._focus_button, 0)
	check(save.bytes() == bytes_before and main.session.snapshot().focused_id == "kim", "CT4 locked icon tap does nothing")
	await _gesture(v._rows[1]._focus_button, 30)
	check(save.bytes() == bytes_before and main.session.snapshot().focused_id == "kim",
		"CT4 drag beginning at icon does not select or buy")
	check(v._scroll.scroll_vertical > 0, "CT4 drag beginning at icon scrolls the list")
	v._scroll.scroll_vertical = 0
	await process_frame
	await _gesture(v._rows[1]._focus_button, 0)
	var after := save.committed().state
	check(after.focused_id == "moc" and after.essence.compare(initial.essence) == 0 and
		after.sigils.kim.phase_units == 100 and after.sigils.moc.phase_units == 200 and after.sigils.moc.level == 50,
		"CT4 tap focus only, durable, phases intact")
	check(v._rows[1]._focus_ring.visible and not v._rows[0]._focus_ring.visible, "CT4 exactly one selected halo")
	check(v._rows[1]._production.text.contains("13,3 giây"), "CT4 selected rate shown")
	save.store.fault = "write"
	await _gesture(v._rows[2]._focus_button, 0)
	check(save.committed().state.focused_id == "moc" and v._rows[1]._focus_ring.visible,
		"CT4 failed durable selection leaves old halo")
	save.store.fault = ""
	await process_frame
	await _gesture(v._rows[2]._focus_button, 0)
	check(save.committed().state.focused_id == "thuy" and v._rows[2]._focus_ring.visible, "CT4 retry selection durable")
	var flashes := v._last_flash_count
	await _gesture(v._rows[0]._button, 0)
	check(save.committed().state.sigils.kim.level == 50 and v._last_flash_count == flashes + 1,
		"CT4 reaching line tier flashes once")
	v.refresh(true)
	check(v._last_flash_count == flashes + 1, "CT4 refresh not repeat flash")
	await _gesture(v._wallet_grid, 0)
	check(v._exchange.visible and v._exchange.exchange_active(), "CT4 flash does not block wallet tap")
	await _gesture(v._exchange._tab_buttons[1], 0)
	var c: LinhAnCuuCungView = v._exchange._cung
	check(c.visible and not v._exchange._all.visible and c._tiers.size() == 8, "CT4 Cuu Cung tab replaces exchange controls")
	check(c._tiers[0] == 2 and c._bonus.text == "+10% Thạch mỗi lượt" and c._total.text.contains("2/32"), "CT4 3 unlocked B2")
	check(c._nearest.text.contains("Ngang 1") and c._nearest.text.contains("150 cấp"), "CT4 nearest eligible line")
	check(c._seals[3].visible and c._levels[3].text == "—", "CT4 locked tile")
	bytes_before = save.bytes()
	v._exchange._all.pressed.emit()
	check(save.bytes() == bytes_before, "CT4 hidden exchange cannot transact")
	_check_labels(v)
	await _gesture(v._exchange._tab_buttons[0], 0)
	check(v._exchange.exchange_active() and v._exchange._all.visible and not c.visible, "CT4 exchange tab restore")
	await _gesture(v._exchange._tab_buttons[1], 0)
	await _gesture(v._exchange._cung_close, 0)
	check(not v._overlay.visible and not v._exchange.visible, "CT4 pinned close")
	main.free()
	check(save.cleanup(), "CT4 clean fixture")

	# Nine-open example from CT1 and a fully completed board; no UI-only fake rewards.
	var f := LinhAnUIFixture.new()
	var levels := [102, 100, 96, 50, 49, 50, 25, 24, 25]
	for i in range(9):
		var row := f.game.state.sigils[f.config.sigils[i].id]
		row.level = levels[i]
		row.ascensions = [3, 2, 2, 0, 0, 0, 0, 0, 0][i]
	var w := VIEW.instantiate() as LinhAnView
	root.add_child(w)
	w.bind(f.adapter())
	w.open_exchange()
	w._exchange.select_tab(1)
	var nine := w._exchange._cung
	check(nine._total.text.contains("7/32") and nine._bonus.text.contains("+35%"), "CT4 concept 9 B7")
	check(nine._nearest.text.contains("Ngang 2") and nine._detail.text == "Thổ +1", "CT4 nearest Tho +1")
	check(nine.position.y + nine.size.y * nine.scale.y < w._exchange._bottom_rule.position.y,
		"CT4 short screen body within frame")
	_check_labels(w)
	f.large()
	w.refresh(true)
	check(nine._total.text.contains("32/32") and nine._nearest.text == "Đã sáng đủ 8 đường", "CT4 completed board")
	w.free()
