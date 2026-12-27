extends RefCounted
class_name CardBuilder

const ACCENT_COLOR := Color(0.91, 0.79, 0.36)
const DESCRIPTION_COLOR := Color(0.66, 0.69, 0.62)
const VALUE_COLOR := Color(0.66, 0.83, 0.92)
const HINT_COLOR := Color(0.52, 0.6, 0.55)
const SUCCESS_COLOR := Color(0.55, 0.78, 0.5)

const HORIZONTAL_MARGIN := 24
const BORDER_WIDTH := 1
const CORNER_RADIUS := 12


static func create_card(
	content: Control, style: StyleBoxFlat, vertical_margin: int
) -> PanelContainer:
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", HORIZONTAL_MARGIN)
	margin.add_theme_constant_override("margin_top", vertical_margin)
	margin.add_theme_constant_override("margin_right", HORIZONTAL_MARGIN)
	margin.add_theme_constant_override("margin_bottom", vertical_margin)
	margin.add_child(content)

	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", style)
	card.add_child(margin)
	return card


static func create_slate_style() -> StyleBoxFlat:
	return _create_style(Color(0.07, 0.08, 0.1, 0.97), Color(0.32, 0.34, 0.42))


static func create_forest_style() -> StyleBoxFlat:
	return _create_style(Color(0.07, 0.09, 0.08, 0.97), Color(0.42, 0.36, 0.2))


static func create_label(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	return label


static func create_colored_label(text: String, font_size: int, color: Color) -> Label:
	var label := create_label(text, font_size)
	label.add_theme_color_override("font_color", color)
	return label


static func create_paragraph(text: String, font_size: int, color: Color) -> Label:
	var label := create_colored_label(text, font_size, color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


static func create_column(separation: int) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", separation)
	return column


static func create_row(separation: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", separation)
	return row


static func create_button(size: Vector2) -> Button:
	var button := Button.new()
	button.custom_minimum_size = size
	button.add_theme_font_size_override("font_size", 18)
	return button


static func _create_style(background: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(BORDER_WIDTH)
	style.set_corner_radius_all(CORNER_RADIUS)
	return style
