extends MarginContainer
class_name MenuFrame

@export var max_width: float = 1504.0
@export var margins := Vector4(48.0, 32.0, 48.0, 28.0)


func _ready() -> void:
	resized.connect(_fit)
	_fit()


static func get_margins(
	view_size: Vector2, smallest: Vector4, widest_content: float, insets: Vector4
) -> Vector4:
	var spare := maxf(view_size.x - insets.x - insets.z - widest_content, 0.0) * 0.5
	return Vector4(
		insets.x + maxf(smallest.x, spare),
		insets.y + smallest.y,
		insets.z + maxf(smallest.z, spare),
		insets.w + smallest.w
	)


func _fit() -> void:
	var fitted := get_margins(size, margins, max_width, SafeArea.get_insets(size))
	add_theme_constant_override("margin_left", roundi(fitted.x))
	add_theme_constant_override("margin_top", roundi(fitted.y))
	add_theme_constant_override("margin_right", roundi(fitted.z))
	add_theme_constant_override("margin_bottom", roundi(fitted.w))
