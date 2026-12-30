class_name OrnamentalTextSeparator
extends HBoxContainer

const LINE := preload("res://assets/ui/frames/ornamental_rule.svg")
const GEM := preload("res://assets/ui/frames/trim_gem.svg")
const GEM_SIZE := Vector2(13, 9)

var framed := false
var font_size := 13
var label: Label


func _ready() -> void:
	add_theme_constant_override(&"separation", 3)
	add_child(_rule(false))
	label = UiParts.label("", font_size, not framed)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if framed:
		var badge := PanelContainer.new()
		badge.custom_minimum_size.y = 24
		var frame := get_theme_stylebox(&"panel", &"ProgressionPair").duplicate() as StyleBoxTexture
		frame.content_margin_top = 2
		frame.content_margin_bottom = 2
		frame.content_margin_left = 10
		frame.content_margin_right = 10
		badge.add_theme_stylebox_override(&"panel", frame)
		add_child(badge)
		badge.add_child(label)
	else:
		add_child(label)
	add_child(_rule(true))


func _rule(mirrored: bool) -> Control:
	var rule := Control.new()
	rule.custom_minimum_size = Vector2(17, GEM_SIZE.y)
	rule.mouse_filter = MOUSE_FILTER_IGNORE
	rule.size_flags_horizontal = SIZE_EXPAND_FILL
	rule.draw.connect(func() -> void:
		var center := rule.size.y * 0.5
		var line := Rect2(0, center - 2, rule.size.x, 4)
		var gem_x := 0.0 if mirrored else rule.size.x - GEM_SIZE.x
		if mirrored:
			_draw_mirror(rule, line)
		else:
			rule.draw_texture_rect(LINE, line, false)
		rule.draw_texture_rect(GEM, Rect2(Vector2(gem_x, center - GEM_SIZE.y * 0.5), GEM_SIZE), false)
	)
	return rule


func _draw_mirror(rule: Control, line: Rect2) -> void:
	rule.draw_set_transform(Vector2(rule.size.x, 0), 0, Vector2(-1, 1))
	rule.draw_texture_rect(LINE, line, false)
	rule.draw_set_transform(Vector2.ZERO)
