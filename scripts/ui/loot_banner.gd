extends CanvasLayer
class_name LootBanner

const SHOW_SECONDS := 4.5
const FADE_SECONDS := 0.3
const BEST_STATS := 3
const ICON_SIZE := Vector2(68.0, 68.0)

@onready var _cards: VBoxContainer = $Cards


func show_item(item: EquipmentItem, catalog: EquipmentCatalog, is_sold: bool) -> void:
	var card := CardBuilder.create_compact_card(_create_content(item, catalog, is_sold))
	card.modulate.a = 0.0
	_ignore_mouse(card)
	_cards.add_child(card)
	var tween := card.create_tween()
	tween.tween_property(card, "modulate:a", 1.0, FADE_SECONDS)
	tween.tween_interval(SHOW_SECONDS)
	tween.tween_property(card, "modulate:a", 0.0, FADE_SECONDS)
	tween.tween_callback(card.queue_free)


func _create_content(
	item: EquipmentItem, catalog: EquipmentCatalog, is_sold: bool
) -> HBoxContainer:
	var rarity := catalog.get_rarity(item.rarity)
	var stats := catalog.describe_values(catalog.get_best_stats(item, BEST_STATS))
	var text := CardBuilder.create_column(2)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	text.add_child(
		CardBuilder.create_colored_label(
			"Neue Ausrüstung · %s" % rarity.display_name, 14, CardBuilder.HINT_COLOR
		)
	)
	text.add_child(CardBuilder.create_paragraph(catalog.get_item_name(item), 22, rarity.color))
	text.add_child(CardBuilder.create_paragraph(stats, 15, CardBuilder.DESCRIPTION_COLOR))
	text.add_child(_create_fate(rarity, is_sold))
	var icon := CardBuilder.create_medallion(catalog.get_item_icon(item))
	icon.custom_minimum_size = ICON_SIZE
	var row := CardBuilder.create_row(16)
	row.add_child(icon)
	row.add_child(text)
	return row


func _create_fate(rarity: EquipmentRarityDefinition, is_sold: bool) -> Label:
	if is_sold:
		return CardBuilder.create_paragraph(
			"Inventar voll: für %d Gold verkauft." % rarity.sell_price, 14, CardBuilder.ACCENT_COLOR
		)
	return CardBuilder.create_paragraph(
		"Gespeichert. Anlegen im Hauptmenü unter „Ausrüstung“.", 14, CardBuilder.SUCCESS_COLOR
	)


func _ignore_mouse(control: Control) -> void:
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in control.get_children():
		if child is Control:
			_ignore_mouse(child)
