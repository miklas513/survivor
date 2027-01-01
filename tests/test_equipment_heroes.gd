extends Node

const TEST_SAVE := "user://test_equipment_heroes.cfg"
const MAGE := &"mage"
const KNIGHT := &"knight"
const ROGUE := &"rogue"

var _failures: Array[String] = []
var _added: Array[EquipmentItem] = []


func _ready() -> void:
	SaveManager.save_path = TEST_SAVE
	SaveManager.equipment_item_added.connect(_added.append)
	_check_own_loadouts()
	_check_moving_items()
	_check_worn_items_are_never_sold()
	_check_added_signal()
	_check_locked_heroes()
	_check_migration()
	_check_migration_follows_the_save()
	_check_migration_of_damaged_saves()
	_check_migration_with_full_bag()
	_check_downgraded_save()
	_check_migration_with_missing_reference()
	_check_damaged_loadouts()
	_check_damaged_items()
	await _check_runs()
	_finish()


func _check_own_loadouts() -> void:
	var inventory := _start_inventory()
	var staff := _add(inventory, 0, &"common")
	var sword := _add(inventory, 0, &"legendary")
	inventory.equip(MAGE, staff)
	inventory.equip(KNIGHT, sword)
	var loaded := _reload()
	_expect(loaded.items.is_empty(), "worn items leave the bag")
	_expect(loaded.get_worn(MAGE)[staff.slot].id == staff.id, "the mage keeps the staff")
	_expect(loaded.get_worn(KNIGHT)[sword.slot].id == sword.id, "the knight keeps the sword")
	_expect(loaded.get_worn(ROGUE).is_empty(), "the rogue wears nothing")
	loaded.unequip(KNIGHT, sword.slot)
	_expect(loaded.get_worn(MAGE).size() == 1, "taking off affects one hero only")
	_expect(loaded.items.size() == 1, "the item returns to the bag")


func _check_moving_items() -> void:
	var inventory := _start_inventory()
	var old := _add(inventory, 0, &"common")
	var wanted := _add(inventory, 0, &"epic")
	inventory.equip(MAGE, old)
	inventory.equip(KNIGHT, wanted)
	_expect(inventory.get_wearer(wanted) == KNIGHT, "the wearer is known")
	_expect(inventory.get_items_of_others(MAGE) == [wanted], "others' items are listed")
	inventory.equip(MAGE, wanted)
	inventory.equip(MAGE, wanted)
	_expect(inventory.get_wearer(wanted) == MAGE, "the item moves to the new hero")
	_expect(inventory.get_wearer(old) == &"" and old in inventory.items, "the old item is free")
	var loaded := _reload()
	_expect(loaded.get_worn(KNIGHT).is_empty(), "the former wearer has an empty slot")
	_expect(loaded.items.size() == 1 and loaded.get_worn(MAGE).size() == 1, "nothing is doubled")


func _check_worn_items_are_never_sold() -> void:
	var inventory := _start_inventory()
	var catalog := inventory.catalog
	for hero_id: StringName in [MAGE, KNIGHT]:
		for slot in catalog.slots.size():
			inventory.equip(hero_id, _add(inventory, slot, &"common"))
	while inventory.items.size() < EquipmentInventory.MAX_ITEMS:
		_add(inventory, 0, &"common")
	var gold := SaveManager.get_gold()
	_expect(not inventory.add(_create(catalog, 0, &"rare")), "the overflow item is refused")
	_expect(SaveManager.get_gold() == gold + 50, "only the new item is sold")
	inventory.unequip(KNIGHT, catalog.slots[0].id)
	_expect(inventory.items.size() == 61, "taking off works with a full bag")
	var loaded := _reload()
	_expect(loaded.items.size() == 61, "a bag above the limit loses nothing")
	_expect(loaded.get_worn(MAGE).size() == 6, "the mage keeps all six items")
	_expect(loaded.get_worn(KNIGHT).size() == 5, "the knight keeps five items")


func _check_added_signal() -> void:
	var inventory := _start_inventory()
	_added.clear()
	var item := _add(inventory, 1, &"rare")
	_expect(_added == [item], "a new item is announced once")
	inventory.equip(MAGE, item)
	inventory.unequip(MAGE, item.slot)
	_expect(_added.size() == 1, "changing clothes is not a new item")


func _check_locked_heroes() -> void:
	var inventory := _start_inventory()
	_expect(inventory.can_wear(KNIGHT), "unlocked heroes wear equipment")
	_expect(not inventory.can_wear(&"druid"), "locked heroes wear nothing")
	SaveManager.unlock_character(&"nobody")
	_expect(not inventory.can_wear(&"nobody"), "unknown heroes wear nothing")


func _check_migration() -> void:
	_write_save(
		KNIGHT, {"items": [_raw(0), _raw(0), _raw(1)], "equipped": [_raw(0, 0.2), _raw(1, 0.3)]}
	)
	SaveManager.load_game()
	var first: Dictionary = SaveManager.data["equipment"].duplicate(true)
	SaveManager.load_game()
	_expect(SaveManager.data["equipment"] == first, "loading twice gives the same result")
	var inventory := EquipmentInventory.new()
	_expect(inventory.items.size() == 3, "identical old items all stay")
	_expect(inventory.get_worn(KNIGHT).size() == 2, "the selected hero gets the worn gear")
	_expect(inventory.get_worn(MAGE).is_empty(), "nobody else gets it")
	var weapon: EquipmentItem = inventory.get_worn(KNIGHT)[inventory.catalog.slots[0].id]
	_expect(is_equal_approx(weapon.stats[&"damage_mult"], 0.2), "the values survive")
	SaveManager.save_game()
	SaveManager.load_game()
	_expect(SaveManager.data["equipment"] == first, "saving and loading again changes nothing")


func _check_migration_follows_the_save() -> void:
	_write_save(KNIGHT, {"items": [], "equipped": [_raw(0)]})
	SaveManager.load_game()
	SaveManager.set_selected_character(ROGUE)
	var inventory := _reload()
	_expect(inventory.get_worn(KNIGHT).size() == 1, "a later hero choice does not move the gear")
	_expect(inventory.get_worn(ROGUE).is_empty(), "the newly chosen hero starts empty")
	inventory.unequip(KNIGHT, inventory.catalog.slots[0].id)
	_expect(_reload().get_worn(KNIGHT).is_empty(), "old gear does not come back")


func _check_migration_of_damaged_saves() -> void:
	_write_save(&"nobody", {"items": [_raw(1)], "equipped": [_raw(0)]})
	_expect(_reload().get_worn(MAGE).size() == 1, "a locked choice falls back to the mage")
	_write_save(&"nobody", {"items": [_raw(1)], "equipped": [_raw(0)]}, ["nobody"])
	_expect(_reload().items.size() == 2, "gear of an unknown hero goes to the bag")
	_write_save(
		MAGE, {"items": ["x", _raw(1), null], "equipped": [3, {"slot": "nose"}, _raw(0), _raw(0)]}
	)
	var inventory := _reload()
	_expect(inventory.get_worn(MAGE).size() == 1, "one item per slot is worn")
	_expect(inventory.items.size() == 2, "the second item of a slot goes to the bag")
	for broken: Variant in ["broken", null, 5, {}, {"a": 1}]:
		_write_save(MAGE, {"items": [_raw(0)], "equipped": broken})
		_expect(_reload().items.size() == 1, "healthy items survive equipped = %s" % [broken])
	for broken: Variant in ["broken", null, 5, {}]:
		_write_save(MAGE, {"items": broken, "equipped": [_raw(0)]})
		_expect(_reload().get_worn(MAGE).size() == 1, "worn gear survives items = %s" % [broken])
	_write_save(MAGE, {})
	_expect(_reload().items.is_empty(), "a save without equipment loads")


func _check_migration_with_full_bag() -> void:
	var bag := []
	for i in EquipmentInventory.MAX_ITEMS:
		bag.append(_raw(i % 6))
	_write_save(KNIGHT, {"items": bag, "equipped": range(6).map(_raw)})
	var inventory := _reload()
	_expect(inventory.items.size() == 60, "a full old bag stays complete")
	_expect(inventory.get_worn(KNIGHT).size() == 6, "with all worn items")
	_expect(SaveManager.get_gold() == 0, "and nothing is sold")


func _check_downgraded_save() -> void:
	_write_save(
		MAGE,
		{
			"items": [_raw_with_id(0, 1), _raw_with_id(1, 2)],
			"loadouts": {"knight": [1]},
			"equipped": [_raw(0), _raw(2)],
		}
	)
	var inventory := _reload()
	_expect(inventory.get_worn(KNIGHT).size() == 1, "existing loadouts stay")
	_expect(inventory.get_worn(MAGE).size() == 2, "old gear is added next to them")
	_expect(inventory.items.size() == 1, "and the bag stays")


func _check_migration_with_missing_reference() -> void:
	_write_save(MAGE, {"items": [], "loadouts": {"knight": [1]}, "equipped": [_raw(0)]})
	var inventory := _reload()
	_expect(inventory.get_worn(KNIGHT).is_empty(), "a missing id never matches migrated gear")
	_expect(inventory.get_worn(MAGE).size() == 1, "the selected hero gets it")


func _check_damaged_loadouts() -> void:
	_write_save(
		MAGE,
		{
			"items":
			[
				_raw_with_id(0, 1),
				_raw_with_id(0, 2),
				_raw_with_id(1, 3),
				_raw_with_id(0, 4),
			],
			"loadouts":
			{
				"mage": [1, 99, "3", null, 0, 2, 4],
				"knight": [1, 3],
				"druid": [4],
				"nobody": [4],
				"rogue": "broken",
				7: [4],
			},
		}
	)
	var inventory := _reload()
	_expect(_ids(inventory.get_worn(MAGE).values()) == [2], "missing and second items are skipped")
	_expect(_ids(inventory.get_worn(KNIGHT).values()) == [1, 3], "one item has one wearer")
	_expect(inventory.get_worn(&"nobody").is_empty(), "unknown heroes are ignored")
	_expect(inventory.get_worn(&"druid").is_empty(), "locked heroes are ignored")
	_expect(_ids(inventory.items) == [4], "their items go to the bag")
	inventory.sell(inventory.items[0])
	var loaded := _reload()
	_expect(loaded.items.is_empty(), "the bag is empty after selling")
	_expect(loaded.get_worn(MAGE).size() + loaded.get_worn(KNIGHT).size() == 3, "worn gear stays")
	for broken: Variant in ["broken", null, [1], 4]:
		_write_save(MAGE, {"items": [_raw_with_id(0, 1)], "loadouts": broken})
		_expect(_reload().items.size() == 1, "items survive loadouts = %s" % [broken])


func _check_damaged_items() -> void:
	var broken_value := _raw_with_id(0, 4)
	broken_value["stats"] = {"damage_mult": []}
	var text_id := _raw(1)
	text_id["id"] = "one"
	_write_save(
		MAGE,
		{
			"items":
			[
				_raw(0),
				_raw_with_id(0, 1),
				_raw_with_id(0, 1),
				_raw_with_id(0, -3),
				text_id,
				broken_value,
			],
			"loadouts": {"mage": [1], "knight": [4]},
		}
	)
	var inventory := _reload()
	_expect(inventory.items.size() == 4, "healthy items without a proper id stay")
	_expect(inventory.get_worn(KNIGHT).is_empty(), "an item with broken values is hidden")
	var ids := _ids(inventory.items + inventory.get_worn(MAGE).values())
	ids.sort()
	_expect(ids == [1, 5, 6, 7, 8], "every item has its own id, 4 is the hidden one: %s" % [ids])


func _check_runs() -> void:
	var inventory := _start_inventory()
	var item := _create(inventory.catalog, 0, &"common")
	item.stats = {&"critical_chance": 0.25}
	inventory.add(item)
	inventory.equip(KNIGHT, item)
	for hero_id: StringName in [KNIGHT, MAGE]:
		SaveManager.set_selected_character(hero_id)
		var game: Node = load("res://scenes/game/game.tscn").instantiate()
		add_child(game)
		await get_tree().physics_frame
		var player := get_tree().get_first_node_in_group("player")
		var expected := 0.25 if hero_id == KNIGHT else 0.0
		_expect(
			is_equal_approx(player.get("critical_chance"), expected),
			"%s plays with the own gear" % hero_id
		)
		RunManager.abort_run()
		game.free()


func _start_inventory() -> EquipmentInventory:
	SaveManager.reset_progress()
	SaveManager.unlock_character(KNIGHT)
	SaveManager.unlock_character(ROGUE)
	return EquipmentInventory.new()


func _reload() -> EquipmentInventory:
	SaveManager.load_game()
	return EquipmentInventory.new()


func _write_save(hero_id: StringName, equipment: Dictionary, more_heroes: Array = []) -> void:
	var config := ConfigFile.new()
	var section := SaveManager.META_SECTION
	config.set_value(section, "version", 1)
	config.set_value(section, "unlocked_characters", ["mage", "knight", "rogue"] + more_heroes)
	config.set_value(section, "selected_character", String(hero_id))
	config.set_value(section, "equipment", equipment)
	config.save(TEST_SAVE)


func _raw(slot: int, damage: float = 0.1) -> Dictionary:
	return {
		"slot": ["weapon", "helmet", "chest", "gloves", "boots", "amulet"][slot],
		"rarity": "common",
		"set": "guardian",
		"stats": {"damage_mult": damage},
	}


func _raw_with_id(slot: int, id: int) -> Dictionary:
	var raw := _raw(slot)
	raw["id"] = id
	return raw


func _ids(items: Array) -> Array:
	return items.map(func(item: EquipmentItem) -> int: return item.id)


func _add(inventory: EquipmentInventory, slot: int, rarity: StringName) -> EquipmentItem:
	var item := _create(inventory.catalog, slot, rarity)
	inventory.add(item)
	return item


func _create(catalog: EquipmentCatalog, slot: int, rarity: StringName) -> EquipmentItem:
	return EquipmentForge.new(catalog).create(
		catalog.slots[slot], catalog.get_rarity(rarity), catalog.sets[0]
	)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _finish() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	if _failures.is_empty():
		print("TEST_EQUIPMENT_HEROES OK")
	else:
		push_error("TEST_EQUIPMENT_HEROES FAILED: " + ", ".join(_failures))
	get_tree().quit(0 if _failures.is_empty() else 1)
