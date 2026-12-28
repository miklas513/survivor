extends RefCounted
class_name BossTreasure

var definition: UniqueItemDefinition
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
	definition = unique
	is_duplicate = inventory.owns_unique(unique.id)


func hand_over() -> void:
	if not is_duplicate:
		_inventory.add(definition.create_item())
		return
	SaveManager.discover(definition.id)
	SaveManager.add_gold(get_gold())


func get_gold() -> int:
	return EquipmentCatalog.UNIQUE_RARITY.sell_price


func get_title() -> String:
	var prefix := "Boss-Schatz doppelt" if is_duplicate else "Boss-Schatz"
	return "%s: %s" % [prefix, definition.display_name]


func get_text() -> String:
	if is_duplicate:
		return "Hast du schon. Für %d Gold verkauft." % get_gold()
	return definition.effect_text


func get_summary() -> String:
	if is_duplicate:
		return "%s (doppelt, +%d Gold)" % [definition.display_name, get_gold()]
	return "%s (%s)" % [definition.display_name, EquipmentCatalog.UNIQUE_RARITY.display_name]
