class_name ReadinessDot
extends Control
## A passive, gold corner marker. It never changes button geometry or input.

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_TOP_RIGHT)
	offset_left = -9
	offset_right = -3
	offset_top = 3
	offset_bottom = 9
	hide()


func _draw() -> void:
	var center := size * 0.5
	draw_circle(center, 3.4, Color("#211524"), true, -1.0, true)
	draw_circle(center, 2.7, Color("#f4c969"), true, -1.0, true)
