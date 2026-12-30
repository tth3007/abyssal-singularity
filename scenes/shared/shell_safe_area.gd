class_name ShellSafeArea
extends RefCounted

static func android_insets(window: Window, logical_size: Vector2) -> Vector4:
	if not OS.has_feature("android"):
		return Vector4.ZERO
	return from_pixels(window.size, logical_size, DisplayServer.get_display_safe_area())


static func from_pixels(
		surface: Vector2i, logical: Vector2, safe: Rect2i
) -> Vector4:
	if surface.x <= 0 or surface.y <= 0:
		return Vector4.ZERO
	var insets := Vector4.ZERO
	var clipped := safe.intersection(Rect2i(Vector2i.ZERO, surface))
	if clipped.has_area():
		var far := surface - clipped.end
		insets = Vector4(clipped.position.x, clipped.position.y, far.x, far.y)
	var scale := logical / Vector2(surface)
	return Vector4(insets.x * scale.x, insets.y * scale.y, insets.z * scale.x, insets.w * scale.y)
