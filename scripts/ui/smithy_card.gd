extends RefCounted
class_name SmithyCard

const ACTION_BUTTON_SIZE := Vector2(150.0, 48.0)
const ICON_SIZE := Vector2(46.0, 46.0)
const RARITY_SHINE := 1.5


static func create(
	icon: Texture2D, color: Color, info: VBoxContainer, button: Button
) -> PanelContainer:
	var row := _create_row(icon, color, info)
	row.add_child(button)
	return CardBuilder.create_compact_card(row)


static func create_without_action(
	icon: Texture2D, color: Color, info: VBoxContainer
) -> PanelContainer:
	return CardBuilder.create_compact_card(_create_row(icon, color, info))


static func create_info(title: String, color: Color) -> VBoxContainer:
	var info := CardBuilder.create_column(3)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(CardBuilder.create_paragraph(title, 17, color))
	return info


static func create_detail(text: String) -> Label:
	return CardBuilder.create_paragraph(text, 14, CardBuilder.DESCRIPTION_COLOR)


static func create_action(text: String, is_possible: bool) -> Button:
	var button := CardBuilder.create_button(ACTION_BUTTON_SIZE)
	button.text = text
	button.disabled = not is_possible
	return button


static func _create_row(icon: Texture2D, color: Color, info: VBoxContainer) -> HBoxContainer:
	var medallion := CardBuilder.create_medallion(icon)
	medallion.custom_minimum_size = ICON_SIZE
	medallion.self_modulate = color * RARITY_SHINE
	var row := CardBuilder.create_row(12)
	row.add_child(medallion)
	row.add_child(info)
	return row
