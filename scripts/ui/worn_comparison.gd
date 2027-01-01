extends VBoxContainer
class_name WornComparison

const FONT_SIZE := 14
const EMPTY_SLOT := "Dieser Platz ist noch leer."


func _init(item: EquipmentItem, inventory: EquipmentInventory) -> void:
	name = "WornComparison"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 0)
	var hero := SaveManager.get_selected_character()
	var worn: EquipmentItem = inventory.get_worn(hero).get(item.slot)
	add_child(
		CardBuilder.create_paragraph(
			_describe_worn(worn, inventory.catalog), FONT_SIZE, CardBuilder.HINT_COLOR
		)
	)
	var changes := EquipmentAdvisor.new(inventory).get_changes(hero, item)
	add_child(ItemComparison.new(changes, inventory.catalog))


func _describe_worn(worn: EquipmentItem, catalog: EquipmentCatalog) -> String:
	if worn == null:
		return EMPTY_SLOT
	return "Angelegt: %s (%s)" % [catalog.get_item_name(worn), catalog.describe_stats(worn)]
