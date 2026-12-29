class_name FooterTab
extends Button

var _badge: ShieldLockBadge


func _ready() -> void:
	_badge = ShieldLockBadge.new()
	_badge.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_badge)
	_badge.set_anchors_and_offsets_preset(PRESET_CENTER)
	_badge.position += Vector2(13, 10)
	_badge.hide()


func set_locked(locked: bool) -> void:
	disabled = locked
	_badge.visible = locked
	self_modulate = Color("#8e829e") if locked else Color.WHITE
