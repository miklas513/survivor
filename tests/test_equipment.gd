extends Node

const TEST_SAVE := "user://test_equipment.cfg"
const ROLLS := 3000

var _failures: Array[String] = []


func _ready() -> void:
	seed(4)
	SaveManager.save_path = TEST_SAVE
	SaveManager.reset_progress()
	_check_forge()
	_check_inventory()
	_check_sets()
	_check_full_inventory()
	_check_damaged_save()
	await _check_run()
	_check_screen()
	_finish()


func _check_forge() -> void:
	var catalog := EquipmentCatalog.new()
	var forge := EquipmentForge.new(catalog)
	_expect(catalog.slots.size() == 6, "six slots")
	for rarity in catalog.rarities:
		var item := forge.create(catalog.slots[0], rarity, catalog.sets[0])
		_expect(item.stats.size() == rarity.stat_count, "%s has its stats" % rarity.id)
		_expect(catalog.is_known(item), "%s is valid" % rarity.id)
	var averages: Array[float] = []
	for rank in 3:
		var sum := 0.0
		for i in ROLLS:
			sum += forge.roll_rarity(rank).rank
		averages.append(sum / ROLLS)
	_expect(
		averages[0] < averages[1] and averages[1] < averages[2],
		"higher difficulty drops better items: %s" % [averages]
	)


func _check_inventory() -> void:
	var inventory := EquipmentInventory.new()
	var first := _create(inventory, 0, 0, &"common")
	var second := _create(inventory, 0, 0, &"legendary")
	inventory.add(first)
	inventory.add(second)
	inventory.equip(&"mage", first)
	inventory.equip(&"mage", second)
	var loaded := EquipmentInventory.new()
	SaveManager.load_game()
	loaded = EquipmentInventory.new()
	_expect(loaded.items.size() == 1, "the replaced item returns to the bag")
	_expect(
		loaded.get_worn(&"mage")[second.slot].stats == second.stats, "equipment survives a restart"
	)
	loaded.sell(loaded.items[0])
	_expect(SaveManager.get_gold() == 20, "selling pays gold")
	loaded.unequip(&"mage", second.slot)
	_expect(
		loaded.get_worn(&"mage").is_empty() and loaded.items.size() == 1, "items can be taken off"
	)
	loaded.sell(loaded.items[0])


func _check_sets() -> void:
	var inventory := EquipmentInventory.new()
	for slot in 6:
		var item := _create(inventory, slot, 0, &"common")
		item.stats = {}
		inventory.add(item)
		inventory.equip(&"mage", item)
		var active := inventory.get_totals(&"mage").size()
		_expect(active == (slot + 1) / 2, "%d pieces give %d bonuses" % [slot + 1, active])


func _check_full_inventory() -> void:
	var inventory := EquipmentInventory.new()
	while inventory.items.size() < EquipmentInventory.MAX_ITEMS:
		inventory.items.append(_create(inventory, 0, 0, &"common"))
	var gold := SaveManager.get_gold()
	_expect(not inventory.add(_create(inventory, 0, 0, &"rare")), "a full bag takes nothing")
	_expect(SaveManager.get_gold() == gold + 50, "the item is sold instead")


func _check_damaged_save() -> void:
	var saved: Dictionary = SaveManager.data["equipment"].duplicate(true)
	SaveManager.data["equipment"] = {"items": [7, {"slot": "nose"}, {}], "equipped": "broken"}
	var inventory := EquipmentInventory.new()
	_expect(
		inventory.items.is_empty() and inventory.get_worn(&"mage").is_empty(),
		"bad items are ignored"
	)
	SaveManager.data["equipment"] = saved


func _check_run() -> void:
	var game: Node = load("res://scenes/game/game.tscn").instantiate()
	add_child(game)
	await get_tree().physics_frame
	var player := get_tree().get_first_node_in_group("player")
	_expect(is_equal_approx(player.get("critical_chance"), 0.08), "set bonuses reach the hero")
	var spawner := game.get_node("EnemySpawner")
	spawner.call("_on_miniboss_died")
	_expect(EquipmentInventory.new().items.size() == 1, "a mini-boss drops an item")
	spawner.call("_on_boss_died")
	_expect(EquipmentInventory.new().items.size() == 3, "a boss drops an item and its treasure")
	RunManager.end_run(true)
	var found: Array = game.get_node("BossLoot").call("get_found_items")
	_expect(found.size() == 3, "the run remembers its loot")
	_expect(game.get_node("GameOverScreen/LootPanel").visible, "the result lists the loot")
	RunManager.abort_run()
	game.free()


func _check_screen() -> void:
	var screen: Node = load("res://scenes/equipment/equipment.tscn").instantiate()
	add_child(screen)
	_expect(screen.get_node("%Worn").get_child_count() == 7, "six slots and one set are listed")
	_expect(screen.get_node("%Items").get_child_count() == 3, "the bag is listed")
	_expect(screen.get_node("%BagLabel").text == "Inventar: 3/60", "the bag size is shown")
	screen.free()


func _create(
	inventory: EquipmentInventory, slot: int, set_index: int, rarity: StringName
) -> EquipmentItem:
	var catalog := inventory.catalog
	return EquipmentForge.new(catalog).create(
		catalog.slots[slot], catalog.get_rarity(rarity), catalog.sets[set_index]
	)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _finish() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	if _failures.is_empty():
		print("TEST_EQUIPMENT OK")
	else:
		push_error("TEST_EQUIPMENT FAILED: " + ", ".join(_failures))
	get_tree().quit(0 if _failures.is_empty() else 1)
