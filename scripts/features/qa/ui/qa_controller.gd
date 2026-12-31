extends RefCounted

const ICON := preload("res://assets/ui/qa/gm_tool_crystal.png")


static func shortcut(orbit: RuneOrbit, callback: Callable) -> void:
	var button := UiParts.button("")
	button.name = "GmEntry"
	button.accessibility_name = "GM"
	button.theme_type_variation = &"OrbitEffectChip"
	button.custom_minimum_size = Vector2(44, 44)
	orbit.add_child(button)
	button.pressed.connect(callback)
	var icon := UiParts.icon(ICON, 0)
	button.add_child(icon)
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icon.offset_left = 4
	icon.offset_right = -4
	icon.offset_top = 3
	icon.offset_bottom = -3
	var mirror := func() -> void:
		var left := orbit._talent.get_rect()
		button.size = left.size
		button.position = Vector2(orbit.size.x - left.end.x, left.position.y)
	orbit.resized.connect(mirror)
	mirror.call()
