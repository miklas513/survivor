extends HBoxContainer
class_name MaterialAmount

const ICON_SIZE := Vector2(24.0, 24.0)
const FONT_SIZE := 15
const GAP := 3

var _label: Label


func _init(icon: Texture2D, text: String, color: Color) -> void:
	add_theme_constant_override("separation", GAP)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var picture := TextureRect.new()
	picture.texture = icon
	picture.custom_minimum_size = ICON_SIZE
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(picture)
	_label = CardBuilder.create_colored_label(text, FONT_SIZE, color)
	add_child(_label)


func show_text(text: String) -> void:
	_label.text = text
