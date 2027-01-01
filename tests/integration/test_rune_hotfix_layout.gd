extends RefCounted

const PORTRAITS: Array[Vector2i] = [Vector2i(320, 568), Vector2i(320, 640), Vector2i(360, 800), Vector2i(412, 915)]

var _tree: SceneTree
var _shell: MainShell
var _failures := PackedStringArray()


func run(tree: SceneTree, shell: MainShell, state_name: String) -> PackedStringArray:
	_tree = tree
	_shell = shell
	var viewport := _tree.root.size
	var locale := TranslationServer.get_locale()
	_check_insets()
	for language: String in ["en", "vi"]:
		_shell._set_language(language)
		for dimensions: Vector2i in PORTRAITS:
			await _check_portrait(dimensions, state_name, language)
	_tree.root.size = viewport
	_tree.root.content_scale_size = Vector2i(320, 568)
	_shell._apply_insets(Vector4.ZERO)
	_shell._set_language(locale)
	await _tree.process_frame
	return _failures


func _check_insets() -> void:
	var surface := Vector2i(1080, 2400)
	var logical := Vector2(360, 800)
	var gesture := ShellSafeArea.from_pixels(surface, logical, Rect2i(0, 72, 1080, 2274))
	var buttons := ShellSafeArea.from_pixels(surface, logical, Rect2i(0, 72, 1080, 2184))
	var immersive := ShellSafeArea.from_pixels(surface, logical, Rect2i(Vector2i.ZERO, surface))
	var cutout := ShellSafeArea.from_pixels(surface, logical, Rect2i(0, 72, 1080, 2328))
	var outside := ShellSafeArea.from_pixels(Vector2i(1080, 2160), Vector2(360, 720),
		Rect2i(0, 0, 1080, 2160))
	if not gesture.is_equal_approx(Vector4(0, 24, 0, 18)):
		_failures.append("Revealed gesture bar did not map to the logical safe rect.")
	if not buttons.is_equal_approx(Vector4(0, 24, 0, 48)):
		_failures.append("Revealed three-button nav did not map to the logical safe rect.")
	if not immersive.is_equal_approx(Vector4.ZERO) or not cutout.is_equal_approx(Vector4(0, 24, 0, 0)):
		_failures.append("Immersive mode keeps its real cutout and has no phantom bottom inset.")
	if not outside.is_equal_approx(Vector4.ZERO):
		_failures.append("System bars outside a shortened surface were double-counted.")


func _check_portrait(dimensions: Vector2i, state_name: String, locale: String) -> void:
	_tree.root.size = dimensions
	_tree.root.content_scale_size = Vector2i(320, 568)
	await _tree.process_frame
	for nav_height: int in [18, 48]:
		_shell._apply_insets(Vector4(0, 24, 0, nav_height))
		await _tree.process_frame
		await _tree.process_frame
		var label := "%s-%dx%d-%s-nav%d" % [state_name, dimensions.x, dimensions.y, locale, nav_height]
		_check_bounds(dimensions, nav_height, label)
		_check_locked_shop(label)
		if nav_height == 48 or dimensions == Vector2i(360, 800):
			await _capture("runes-" + label)
		print("Checked compact Rune layout at " + label)


func _check_bounds(dimensions: Vector2i, nav_height: int, label: String) -> void:
	var runes := _shell._runes
	var available := Rect2(0, 24, _shell.size.x, _shell.size.y - 24 - nav_height).grow(0.5)
	var page := runes.get_global_rect().grow(0.5)
	_check_mode_strip(runes, label)
	var tabs: Array[Button] = _shell._navigation.tabs.filter(func(tab: Button) -> bool: return tab.visible)
	for control: Control in [_shell._header, runes] + tabs:
		if not available.encloses(control.get_global_rect()):
			_failures.append("%s: safe area excludes %s %s." % [label, control.name, control.get_global_rect()])
	var targets: Array[Button] = [runes._orbit._core]
	targets.append_array(runes._modes)
	targets.append_array(runes._orbit._buttons)
	for target: Button in targets:
		var height := 48.0
		if runes._modes.has(target):
			height = 44.0
		elif runes._compact and target in [runes._card._action, runes._card._ascend]:
			height = 44.0
		if target.is_visible_in_tree() and (
			target.size.x < (44 if runes._modes.has(target) else 48) or target.size.y < height or not page.encloses(target.get_global_rect())
		):
			_failures.append("%s: Rune target %s is clipped or too small." % [label, target.name])
	_check_header(label)
	_check_orbit(runes._orbit, label)
	if not page.encloses(runes._overview.get_global_rect()) or _shell._scroll.visible or runes._card.is_visible_in_tree():
		_failures.append("%s: Rune overview must fit, detail hidden until selection." % label)


func _check_orbit(orbit: RuneOrbit, label: String) -> void:
	var center := orbit.get_global_rect().position + Vector2(orbit.size.x, orbit.circle_height()) * 0.5
	var count := orbit._buttons.size()
	for index: int in count:
		var button := orbit._buttons[index]
		var current := button.get_global_rect()
		var portrait := button._portrait.get_global_rect()
		var theta := -PI * 0.5 + TAU * index / count
		var expected := center + Vector2.from_angle(theta) * orbit._radius()
		if not current.get_center().is_equal_approx(portrait.get_center()) or current.get_center().distance_to(expected) > 0.6:
			_failures.append("%s: %s portrait is off the 36° circular layout." % [label, button.name])
		if not portrait.size.is_equal_approx(orbit._buttons[0]._portrait.size) or not current.encloses(button._seal.get_global_rect()):
			_failures.append("%s: %s has inconsistent portrait or seal geometry." % [label, button.name])
		var nominal_hit := maxf(48.0, 2.0 * (button._visual_radius + 3.0))
		if not is_equal_approx(current.size.x, nominal_hit) or not is_equal_approx(
				portrait.size.x, (button._visual_radius - 2.0) * 2.0 * 0.95):
			_failures.append("%s: %s artwork or original hit bounds were resized incorrectly." % [label, button.name])
		if button._lotus.visible or button._lotus.mouse_filter != Control.MOUSE_FILTER_IGNORE:
			_failures.append("%s: %s has a visible or interactive lotus." % [label, button.name])
		var next := orbit._buttons[(index + 1) % count].get_global_rect()
		if current.get_center().distance_to(next.get_center()) < 47.5:
			_failures.append("%s: adjacent circular Rune touch targets overlap." % label)


func _check_mode_strip(runes: RuneScreen, label: String) -> void:
	var prior := Rect2()
	var mode_frame := runes._modes[0].get_theme_stylebox(&"normal") as StyleBoxTexture
	for button: Button in runes._modes:
		var target := button.get_global_rect()
		if prior.has_area() and (not is_equal_approx(target.get_center().y, prior.get_center().y) or target.intersects(prior)):
			_failures.append("%s: buy-mode targets must align without overlap." % label)
		for state: StringName in [&"normal", &"pressed", &"hover_pressed"]:
			var frame := button.get_theme_stylebox(state) as StyleBoxTexture
			if frame == null or frame.expand_margin_top != mode_frame.expand_margin_top or (
				frame.expand_margin_bottom != mode_frame.expand_margin_bottom or target.size.y < 44
			):
				_failures.append("%s: %s must match the buy-mode row height." % [label, state])
		prior = target


func _check_header(label: String) -> void:
	var header := _shell._header
	var essence := header.wallets[0].get_global_rect()
	var stones := header.wallets[1].get_global_rect()
	var bounds := header.get_global_rect().grow(0.5)
	if not bounds.encloses(essence) or not bounds.encloses(stones) or stones.position.y <= essence.end.y \
		or absf(stones.size.x - (header.size.x - 8) / 3.0) > 3.0:
		_failures.append("%s: Essence spans the upper frame and stones occupy one third of the lower row." % label)
	for index: int in header.wallets.size():
		if not header.wallets[index].is_visible_in_tree():
			continue
		var wallet := header.wallets[index].get_global_rect()
		var crystal := header._crystals[index].get_global_rect()
		var amount := header._amounts[index].get_global_rect()
		if not wallet.grow(0.5).encloses(crystal) or not wallet.grow(0.5).encloses(amount) or crystal.intersects(amount):
			_failures.append("%s: compact wallet icon/amount must be separated and contained." % label)
		var detail := header._secondary[index]
		if detail.visible and (not wallet.grow(0.5).encloses(detail.get_global_rect()) or amount.intersects(detail.get_global_rect())):
			_failures.append("%s: visible wallet detail must fit its row." % label)
	for button: Button in header._stats:
		var rect := button.get_global_rect()
		if rect.size.y < 24 or not bounds.encloses(rect) or rect.position.y < essence.end.y or rect.end.y > stones.position.y:
			_failures.append("%s: stat button is clipped or outside the shared Essence frame." % label)


func _check_locked_shop(label: String) -> void:
	for index: int in [1, 2]:
		var tab := _shell._navigation.tabs[index] as FooterTab
		if not tab.disabled:
			continue
		var seal := tab._seal.get_global_rect()
		if tab._seal._state != SealOverlay.State.SEALED or not seal.get_center().is_equal_approx(tab.get_global_rect().get_center()) or not tab.get_global_rect().encloses(seal):
			_failures.append("%s: the footer seal must wrap the art within the tab." % label)


func _capture(label: String) -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--capture-dir="):
			await RenderingServer.frame_post_draw
			var file := argument.trim_prefix("--capture-dir=").path_join(label + ".png")
			if _tree.root.get_texture().get_image().save_png(file) != OK:
				_failures.append("Could not save " + file)
