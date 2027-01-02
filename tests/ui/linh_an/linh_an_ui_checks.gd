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
	check(view._rows[4]._button.get_node("Visual/Text").text == "Mở Ấn", "next unlock CTA")
	check(view._rows[4]._button.disabled, "next unlock missing funds")
	check(view._rows[5]._seal.visible and not view._rows[5]._button.visible, "later locked")
	check(view._wallet_amounts[4].text == "—", "locked wallet")
	_check_labels(view)
	var count := fixture.quote_calls
	view.refresh()
	fixture.game.state.sigils["kim"].phase_ms += 1
	view.refresh()
	check(fixture.quote_calls == count, "no quote recomputation on phase-only changes")
	check(view._rows[0]._fill.size.x > 95.0, "phase progress updated")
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
