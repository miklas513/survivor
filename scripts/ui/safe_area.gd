extends RefCounted
class_name SafeArea
## Converts the platform safe area into viewport-space insets.


static func get_insets(viewport_size: Vector2) -> Vector4:
	if not OS.has_feature("mobile"):
		return Vector4.ZERO
	var screen_size := DisplayServer.screen_get_size()
	return calculate_insets(DisplayServer.get_display_safe_area(), screen_size, viewport_size)


static func calculate_insets(safe_area: Rect2i, screen_size: Vector2i, viewport_size: Vector2) -> Vector4:
	if screen_size.x <= 0 or screen_size.y <= 0 or safe_area.size.x <= 0 or safe_area.size.y <= 0:
		return Vector4.ZERO

	var scale := Vector2(
		viewport_size.x / float(screen_size.x),
		viewport_size.y / float(screen_size.y),
	)
	var left := clampf(float(safe_area.position.x) * scale.x, 0.0, viewport_size.x)
	var top := clampf(float(safe_area.position.y) * scale.y, 0.0, viewport_size.y)
	var right := clampf(float(screen_size.x - safe_area.position.x - safe_area.size.x) * scale.x, 0.0, viewport_size.x)
	var bottom := clampf(float(screen_size.y - safe_area.position.y - safe_area.size.y) * scale.y, 0.0, viewport_size.y)
	return Vector4(left, top, right, bottom)
