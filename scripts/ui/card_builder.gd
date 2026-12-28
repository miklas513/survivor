extends RefCounted
class_name CardBuilder

const ACCENT_COLOR := Color(1.0, 0.86, 0.45)
const DESCRIPTION_COLOR := Color(0.8, 0.8, 0.86)
const VALUE_COLOR := Color(0.66, 0.83, 0.92)
const HINT_COLOR := Color(0.66, 0.65, 0.72)
const SUCCESS_COLOR := Color(0.55, 0.78, 0.5)

const CARD_VARIATION := &"CardPanel"
const COMPACT_CARD_VARIATION := &"CompactCardPanel"
const MEDALLION_VARIATION := &"MedallionPanel"
const MEDALLION_SIZE := Vector2(84.0, 84.0)


static func create_card(content: Control) -> PanelContainer:
	var card := PanelContainer.new()
	card.theme_type_variation = CARD_VARIATION
	card.add_child(content)
	return card


static func create_compact_card(content: Control) -> PanelContainer:
	var card := create_card(content)
	card.theme_type_variation = COMPACT_CARD_VARIATION
	return card


static func create_medallion(icon: Texture2D) -> PanelContainer:
	var picture := TextureRect.new()
	picture.texture = icon
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	var medallion := PanelContainer.new()
	medallion.theme_type_variation = MEDALLION_VARIATION
	medallion.custom_minimum_size = MEDALLION_SIZE
	medallion.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	medallion.add_child(picture)
	return medallion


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
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", 18)
	return button


static func create_step(color: Color, size: Vector2) -> Panel:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(roundi(size.y * 0.5))
	var step := Panel.new()
	step.custom_minimum_size = size
	step.mouse_filter = Control.MOUSE_FILTER_IGNORE
	step.add_theme_stylebox_override("panel", style)
	return step
