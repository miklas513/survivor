extends RefCounted
class_name UniqueCard

const CARD_VARIATION := &"UniqueCardPanel"
const DETAIL_FONT_SIZE := 14


static func frame(card: PanelContainer) -> void:
	card.theme_type_variation = CARD_VARIATION


static func add_details(info: VBoxContainer, definition: UniqueItemDefinition) -> void:
	var rarity := EquipmentCatalog.UNIQUE_RARITY
	var origin := "%s · Boss: %s" % [rarity.display_name, definition.boss_name]
	info.add_child(
		CardBuilder.create_paragraph(
			definition.effect_text, DETAIL_FONT_SIZE, CardBuilder.ACCENT_COLOR
		)
	)
	info.add_child(CardBuilder.create_colored_label(origin, DETAIL_FONT_SIZE, rarity.color))
