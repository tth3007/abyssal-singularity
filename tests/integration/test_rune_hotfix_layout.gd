extends RefCounted

const PORTRAITS: Array[Vector2i] = [Vector2i(320, 640), Vector2i(360, 800), Vector2i(412, 915)]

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
	_tree.root.content_scale_size = viewport
	_shell._apply_insets(Vector4.ZERO)
	_shell._set_language(locale)
	await _tree.process_frame
	return _failures


func _check_insets() -> void:
	var surface := Vector2i(1080, 2400)
	var logical := Vector2(360, 800)
	var gesture := ShellSafeArea.from_pixels(surface, logical, Rect2i(0, 72, 1080, 2274), surface, 480)
	var buttons := ShellSafeArea.from_pixels(surface, logical, Rect2i(0, 72, 1080, 2184), surface, 480)
	var missing := ShellSafeArea.from_pixels(surface, logical, Rect2i(Vector2i.ZERO, surface), surface, 480)
	var outside := ShellSafeArea.from_pixels(Vector2i(1080, 2160), Vector2(360, 720),
		Rect2i(0, 0, 1080, 2160), surface, 480)
	if not gesture.is_equal_approx(Vector4(0, 24, 0, 18)):
		_failures.append("Gesture bar did not map to the logical safe rect.")
	if not buttons.is_equal_approx(Vector4(0, 24, 0, 48)):
		_failures.append("Three-button nav did not map to the logical safe rect.")
	if not missing.is_equal_approx(Vector4(0, 24, 0, 48)):
		_failures.append("Fallback did not reserve room for three-button nav.")
	if not outside.is_equal_approx(Vector4.ZERO):
		_failures.append("System bars outside a shortened surface were double-counted.")


func _check_portrait(dimensions: Vector2i, state_name: String, locale: String) -> void:
	_tree.root.size = dimensions
	_tree.root.content_scale_size = dimensions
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
	var available := Rect2(0, 24, dimensions.x, dimensions.y - 24 - nav_height).grow(0.5)
	var page := runes.get_global_rect().grow(0.5)
	_check_mode_strip(runes, label)
	var tabs: Array[Button] = _shell._navigation.tabs.filter(func(tab: Button) -> bool: return tab.visible)
	for control: Control in [_shell._header, runes] + tabs:
		if not available.encloses(control.get_global_rect()):
			_failures.append("%s: safe area excludes %s %s." % [label, control.name, control.get_global_rect()])
	var targets: Array[Button] = [runes._card._action, runes._card._ascend, runes._orbit._core]
	targets.append_array(runes._modes)
	targets.append_array(runes._orbit._buttons)
	for target: Button in targets:
		if target.is_visible_in_tree() and (target.size.x < 48 or target.size.y < 48 or not page.encloses(target.get_global_rect())):
			_failures.append("%s: Rune target %s is clipped or too small." % [label, target.name])
	_check_header(label)
	for index: int in runes._orbit._buttons.size():
		var button := runes._orbit._buttons[index]
		var current := button.get_global_rect()
		if not current.get_center().is_equal_approx(button._portrait.get_global_rect().get_center()):
			_failures.append("%s: %s portrait is not centered." % [label, button.name])
		if button._lock.visible and not current.encloses(button._lock.get_global_rect()):
			_failures.append("%s: %s lock badge is clipped." % [label, button.name])
		var next := runes._orbit._buttons[(index + 1) % runes._orbit._buttons.size()].get_global_rect()
		if current.grow(-0.5).intersects(next.grow(-0.5)):
			_failures.append("%s: adjacent Rune touch targets overlap." % label)
	if not page.encloses(runes._card.get_global_rect()) or _shell._scroll.visible:
		_failures.append("%s: Rune detail is clipped or Rune page is scrolling." % label)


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
				frame.expand_margin_bottom != mode_frame.expand_margin_bottom or target.size.y < 48
			):
				_failures.append("%s: %s must match the buy-mode row height." % [label, state])
		prior = target


func _check_header(label: String) -> void:
	var header := _shell._header
	var wallets := header.get_child(0)
	if not wallets.get_child(0).size.is_equal_approx(wallets.get_child(1).size):
		_failures.append("%s: wallets must have equal size." % label)
	var income := header._income.get_global_rect()
	var reward := header._rebirth_reward.get_global_rect()
	if not is_equal_approx(reward.position.y, income.position.y) or not is_equal_approx(reward.size.y, income.size.y) or reward.size.y <= 0.0:
		_failures.append("%s: the wallets must reserve the same space for their secondary line." % label)
	for button: Button in header._stats:
		if button.size.y < 48 or not header.get_global_rect().grow(0.5).encloses(button.get_global_rect()):
			_failures.append("%s: stat button is clipped or too small." % label)


func _check_locked_shop(label: String) -> void:
	var shop := _shell._navigation.tabs[2] as FooterTab
	if not shop.disabled:
		return
	var badge := shop._badge.get_global_rect().get_center()
	var icon_center := shop.get_global_rect().get_center()
	if (not shop._badge.visible or badge.x <= icon_center.x + 14 or badge.y >= icon_center.y
		or not shop.get_global_rect().encloses(shop._badge.get_global_rect())):
		_failures.append("%s: locked Soul Shop badge must be at the tab’s top right, clear of the icon." % label)
	var opacity := shop.get_theme_color(&"icon_disabled_color").a
	if opacity < 0.75 or opacity > 0.85:
		_failures.append("%s: locked Soul Shop icon should remain recognizable." % label)


func _capture(label: String) -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--capture-dir="):
			await RenderingServer.frame_post_draw
			var file := argument.trim_prefix("--capture-dir=").path_join(label + ".png")
			if _tree.root.get_texture().get_image().save_png(file) != OK:
				_failures.append("Could not save " + file)
