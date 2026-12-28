extends Control

@onready var _content: MarginContainer = %SafeContent


func _ready() -> void:
	%Background.color = get_theme_color(&"background", &"ShellTokens")
	resized.connect(_refresh_safe_area)
	_refresh_safe_area()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED and is_node_ready():
		_refresh_safe_area()


func _refresh_safe_area() -> void:
	var padding: int = get_theme_constant(&"spacing_16", &"ShellTokens")
	var insets := Vector4.ZERO
	if OS.has_feature("android") and get_window().size.x > 0 and get_window().size.y > 0:
		var window_pixels := Rect2i(get_window().position, get_window().size)
		var safe_pixels: Rect2i = DisplayServer.get_display_safe_area().intersection(window_pixels)
		if safe_pixels.has_area():
			var scale_to_ui: Vector2 = size / Vector2(window_pixels.size)
			var start: Vector2 = Vector2(safe_pixels.position - window_pixels.position) * scale_to_ui
			var end: Vector2 = Vector2(window_pixels.end - safe_pixels.end) * scale_to_ui
			insets = Vector4(start.x, start.y, end.x, end.y)

	_content.add_theme_constant_override(&"margin_left", padding + ceili(insets.x))
	_content.add_theme_constant_override(&"margin_top", padding + ceili(insets.y))
	_content.add_theme_constant_override(&"margin_right", padding + ceili(insets.z))
	_content.add_theme_constant_override(&"margin_bottom", padding + ceili(insets.w))
