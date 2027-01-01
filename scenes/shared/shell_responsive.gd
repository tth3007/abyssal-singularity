class_name ShellResponsive
extends RefCounted
## Apply layout changes without touching game state or safe-area coordinates.


static func apply(shell: Variant, insets: Vector4) -> void:
	if shell._runes != null:
		var available: float = shell.size.y - insets.y - insets.w
		shell._runes.set_compact(available < 740.0, available < 590.0)
		shell._navigation.set_compact(available < 590.0)
		shell._header.set_compact(available <= 540.0)
		shell._stack.add_theme_constant_override(&"separation", 1 if available <= 540.0 else 3)
		pages(shell, available < 590.0)
	if shell._insets.is_equal_approx(insets):
		return
	shell._insets = insets
	var padding: int = shell.get_theme_constant(&"spacing_8", &"ShellTokens")
	shell._content.add_theme_constant_override(&"margin_left", padding + ceili(insets.x))
	shell._content.add_theme_constant_override(&"margin_top", 6 + ceili(insets.y))
	shell._content.add_theme_constant_override(&"margin_right", padding + ceili(insets.z))
	shell._content.add_theme_constant_override(&"margin_bottom", padding + ceili(insets.w))
	if shell._notice_popup != null:
		shell._notice_popup.set_insets(insets)
	if shell._dialog != null:
		shell._dialog.set_insets(insets)
	if shell._stat_popover != null:
		shell._stat_popover.set_insets(insets)


static func pages(shell: Variant, short: bool) -> void:
	if shell._refine_dock == null:
		return
	shell._awakening.set_short(short)
	shell._singularity.set_short(short)
	var pin: bool = short and shell._awakening.visible and shell._awakening._subtabs.selected == 3
	shell._awakening._refinement.set_compact(pin)
	shell._scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED if pin or shell._section == "soul_shop" else ScrollContainer.SCROLL_MODE_AUTO
