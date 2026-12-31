extends RefCounted

const ICON := preload("res://assets/ui/qa/gm_tool_crystal.png")


static func shortcut(orbit: RuneOrbit, callback: Callable) -> void:
	var button := orbit.corner_action("GmEntry", ICON, callback)
	button.accessibility_name = "GM"
	var position_entry := func() -> void:
		var right := orbit._settings.get_rect()
		button.size = right.size
		button.position = Vector2(right.position.x - right.size.x - 4, right.position.y) if orbit.size.y >= 280.0 \
			else Vector2(right.position.x, right.position.y - right.size.y - 4)
	orbit.resized.connect(position_entry)
	position_entry.call()
