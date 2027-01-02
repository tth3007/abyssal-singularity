class_name LinhAnQaSkin
extends RefCounted

## Visual helpers using the approved V2 theme. No runtime dependencies.
const MUTED := Color("#b3a3c7")


static func button(text: String, variation: StringName, size_: int) -> Button:
	var button := Button.new()
	button.text = text
	button.theme_type_variation = variation
	button.custom_minimum_size.y = 44
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", size_)
	button.mouse_filter = Control.MOUSE_FILTER_PASS
	return button


static func label(text: String, size_: int, color := Color("#f5edf9")) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", size_)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


static func wrap(text: String) -> Label:
	var result := label(text, 12, MUTED)
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result.custom_minimum_size.x = 1
	return result


static func rule(parent: Container) -> void:
	var line := ColorRect.new()
	line.color = Color("#72578d")
	line.custom_minimum_size.y = 1
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(line)
