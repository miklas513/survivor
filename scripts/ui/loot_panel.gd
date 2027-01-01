extends PanelContainer
class_name LootPanel

signal equipment_requested

const ICON_SIZE := Vector2(46.0, 46.0)
const MAX_LIST_HEIGHT := 380.0
const CARD_HEIGHT := 168.0

@onready var _scroll: ScrollContainer = %Scroll
@onready var _items: VBoxContainer = %Items
@onready var _equipment_button: Button = %EquipmentButton


func _ready() -> void:
	_equipment_button.pressed.connect(equipment_requested.emit)
	hide()


func show_items(found: Array[EquipmentItem], sold: Array[EquipmentItem]) -> void:
	for child in _items.get_children():
		child.free()
	var inventory := EquipmentInventory.new()
	for item in found:
		_items.add_child(_create_card(item, inventory, item in sold))
	_scroll.custom_minimum_size.y = minf(found.size() * CARD_HEIGHT, MAX_LIST_HEIGHT)
	visible = not found.is_empty()


func _create_card(
	item: EquipmentItem, inventory: EquipmentInventory, is_sold: bool
) -> PanelContainer:
	var catalog := inventory.catalog
	var rarity := catalog.get_rarity(item.rarity)
	var info := CardBuilder.create_column(2)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(CardBuilder.create_paragraph(catalog.get_item_name(item), 17, rarity.color))
	info.add_child(CardBuilder.create_colored_label(rarity.display_name, 14, rarity.color))
	if is_sold:
		info.add_child(
			CardBuilder.create_paragraph(catalog.describe_sale(item), 14, CardBuilder.ACCENT_COLOR)
		)
	else:
		info.add_child(
			CardBuilder.create_paragraph(
				catalog.describe_loot(item, item.stats.size()), 14, CardBuilder.DESCRIPTION_COLOR
			)
		)
		info.add_child(WornComparison.new(item, inventory))
	var icon := CardBuilder.create_medallion(catalog.get_item_icon(item))
	icon.custom_minimum_size = ICON_SIZE
	var row := CardBuilder.create_row(12)
	row.add_child(icon)
	row.add_child(info)
	return CardBuilder.create_compact_card(row)
