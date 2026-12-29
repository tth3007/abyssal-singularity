class_name ShellSafeArea
extends RefCounted

const BASE_DPI := 160.0
const STATUS_BAR_DP := 24
const NAV_BAR_DP := 48


static func android_insets(window: Window, logical_size: Vector2) -> Vector4:
	if not OS.has_feature("android"):
		return Vector4.ZERO
	return from_pixels(window.size, logical_size, DisplayServer.get_display_safe_area(),
		DisplayServer.screen_get_size(), DisplayServer.screen_get_dpi())


static func from_pixels(
		surface: Vector2i, logical: Vector2, safe: Rect2i, display: Vector2i, dpi: int
) -> Vector4:
	if surface.x <= 0 or surface.y <= 0:
		return Vector4.ZERO
	var insets := Vector4.ZERO
	var clipped := safe.intersection(Rect2i(Vector2i.ZERO, surface))
	if clipped.has_area():
		var far := surface - clipped.end
		insets = Vector4(clipped.position.x, clipped.position.y, far.x, far.y)
	# The engine's usable rectangle already accounts for system bars and cutouts.
	# Keep a reserve only on surfaces that are not already shortened by the OS.
	if display.y <= 0 or display.y == surface.y:
		var density := maxf(float(dpi) / BASE_DPI, 1.0)
		# OEMs may omit system edges when reporting a safe rectangle. Keep space
		# for the larger three-button bar if no bottom inset was reported.
		if is_zero_approx(insets.y):
			insets.y = STATUS_BAR_DP * density
		if is_zero_approx(insets.w):
			insets.w = NAV_BAR_DP * density
	var scale := logical / Vector2(surface)
	return Vector4(insets.x * scale.x, insets.y * scale.y, insets.z * scale.x, insets.w * scale.y)
