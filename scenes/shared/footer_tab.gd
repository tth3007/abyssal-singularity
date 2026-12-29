class_name FooterTab
extends Button

var _badge: ShieldLockBadge


func _ready() -> void:
	_badge = ShieldLockBadge.new()
	_badge.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_badge)
	_badge.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT)
	_badge.offset_left = -20.0
	_badge.offset_top = 2.0
	_badge.offset_right = -3.0
	_badge.offset_bottom = 20.0
	_badge.hide()
	add_theme_color_override(&"icon_disabled_color", Color(1.0, 1.0, 1.0, 0.82))


func set_locked(locked: bool) -> void:
	disabled = locked
	_badge.visible = locked
