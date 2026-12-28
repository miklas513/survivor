extends RefCounted
class_name BossTreasure

var item: EquipmentItem
var is_duplicate: bool

var _inventory: EquipmentInventory


static func roll(
	inventory: EquipmentInventory, boss_id: StringName, difficulty: DifficultyDefinition
) -> BossTreasure:
	var unique := inventory.catalog.get_unique_of_boss(boss_id)
	if unique == null:
		push_error("BossTreasure: no unique item for boss '%s'" % boss_id)
		return null
	if inventory.has_found_unique(unique.id) and randf() >= difficulty.unique_drop_chance:
		return null
	return BossTreasure.new(inventory, unique)


func _init(inventory: EquipmentInventory, unique: UniqueItemDefinition) -> void:
	_inventory = inventory
	item = unique.create_item()
	is_duplicate = inventory.owns_unique(unique.id)


func hand_over() -> void:
	if not is_duplicate:
		_inventory.add(item)
		return
	SaveManager.discover(item.unique_id)
	SaveManager.add_gold(_inventory.get_price(item))
