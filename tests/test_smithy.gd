extends Node

const TEST_SAVE := "user://test_smithy.cfg"
const SMITHY_SCENE := preload("res://scenes/smithy/smithy.tscn")
const MATERIALS: Array[StringName] = [&"wood", &"ore", &"leather", &"herbs", &"crystal"]
const PLENTY := 100000

var _failures: Array[String] = []


func _ready() -> void:
	SaveManager.save_path = TEST_SAVE
	_check_paying()
	_check_upgrading()
	_check_unique_items()
	_check_crafting()
	_check_full_bag()
	_check_broken_levels()
	_check_screen()
	_finish()


func _start(amount: int) -> Smithy:
	SaveManager.reset_progress()
	SaveManager.add_gold(amount)
	for id in MATERIALS:
		SavedMaterials.stage(id, amount)
	return Smithy.new(EquipmentInventory.new())


func _check_paying() -> void:
	_start(10)
	var price: Dictionary[StringName, int] = {&"wood": 4, &"ore": 11}
	_expect(not SavedMaterials.pay(5, price), "missing ore refuses the payment")
	_expect(SaveManager.get_gold() == 10, "a refused payment takes no gold")
	_expect(SavedMaterials.get_amount(&"wood") == 10, "a refused payment takes no wood")
	price[&"ore"] = 10
	_expect(SavedMaterials.pay(5, price), "the exact amount is enough")
	SaveManager.load_game()
	_expect(SaveManager.get_gold() == 5, "paid gold is saved")
	_expect(SavedMaterials.get_amount(&"wood") == 6, "paid wood is saved")
	_expect(SavedMaterials.get_amount(&"ore") == 0, "all ore is used")


func _check_upgrading() -> void:
	var smithy := _start(PLENTY)
	var item := _add_item(smithy, &"common")
	smithy.inventory.equip(&"mage", item)
	var stat: StringName = item.stats.keys()[0]
	var base := item.stats[stat]
	var wood := SavedMaterials.get_amount(&"wood")
	var first := smithy.get_upgrade_price(item)
	_expect(first.gold == Smithy.UPGRADE_PRICE.gold_per_level, "the first step costs gold")
	_expect(first.materials.keys() == [&"wood", &"ore"], "the first step needs only basics")
	_expect(smithy.upgrade(item), "a worn item can be upgraded")
	_expect(SavedMaterials.get_amount(&"wood") == wood - first.materials[&"wood"], "it costs wood")
	_expect(is_equal_approx(item.stats[stat], base * 1.1), "one level adds 10 percent")
	_expect(smithy.inventory.catalog.get_item_name(item).ends_with(" +1"), "the name shows it")
	_expect(smithy.get_upgrade_price(item).gold == first.gold * 2, "the next step costs more")
	var stored := EquipmentInventory.new().get_worn(&"mage").values()[0] as EquipmentItem
	_expect(stored.level == 1, "the level is saved")
	_expect(is_equal_approx(stored.stats[stat], base * 1.1), "loading does not add it twice")
	while smithy.can_upgrade(item):
		smithy.upgrade(item)
	_expect(item.level == EquipmentItem.MAX_LEVEL, "upgrades stop at the last level")
	_expect(is_equal_approx(item.stats[stat], base * 2.0), "the last level doubles the values")
	var gold := SaveManager.get_gold()
	_expect(not smithy.upgrade(item) and SaveManager.get_gold() == gold, "no payment after that")


func _check_unique_items() -> void:
	var smithy := _start(PLENTY)
	var definition := smithy.inventory.catalog.uniques[0]
	var item := definition.create_item()
	smithy.inventory.add(item)
	smithy.upgrade(item)
	smithy.upgrade(item)
	var stored := EquipmentInventory.new().items[0]
	var stat: StringName = definition.stats.keys()[0]
	_expect(stored.level == 2, "boss treasures keep their level")
	_expect(is_equal_approx(stored.stats[stat], definition.stats[stat] * 1.2), "and their strength")


func _check_crafting() -> void:
	var smithy := _start(0)
	var catalog := smithy.inventory.catalog
	var recipe := smithy.recipes[0]
	_expect(smithy.recipes.size() == catalog.rarities.size(), "every rarity has a recipe")
	_expect(smithy.craft(recipe, catalog.slots[1], catalog.sets[2]) == null, "nothing is free")
	_expect(smithy.inventory.items.is_empty(), "a refused order gives no item")
	smithy = _start(PLENTY)
	var wood := 0
	for wanted in smithy.recipes:
		wood += wanted.materials[&"wood"]
		var item := smithy.craft(wanted, catalog.slots[1], catalog.sets[2])
		_expect(item.rarity == wanted.rarity, "%s is crafted" % wanted.rarity)
		_expect(item.slot == catalog.slots[1].id, "the slot can be chosen")
		_expect(item.set_id == catalog.sets[2].id, "the set can be chosen")
	_expect(EquipmentInventory.new().items.size() == 4, "crafted items are saved")
	_expect(SavedMaterials.get_amount(&"wood") == PLENTY - wood, "the recipes cost wood")


func _check_full_bag() -> void:
	var smithy := _start(PLENTY)
	while not smithy.inventory.is_full():
		_add_item(smithy, &"common")
	var catalog := smithy.inventory.catalog
	var gold := SaveManager.get_gold()
	_expect(not smithy.can_craft(smithy.recipes[0]), "a full bag stops crafting")
	_expect(smithy.craft(smithy.recipes[0], catalog.slots[0], catalog.sets[0]) == null, "no item")
	_expect(SaveManager.get_gold() == gold, "a full bag costs nothing")


func _check_broken_levels() -> void:
	_expect(EquipmentItem.from_dictionary({}).level == 0, "old items start at level 0")
	_expect(EquipmentItem.from_dictionary({"level": 99}).level == 10, "levels are limited")
	_expect(EquipmentItem.from_dictionary({"level": "x"}).level == 0, "broken levels are ignored")


func _check_screen() -> void:
	var smithy := _start(0)
	_start(smithy.recipes[0].gold)
	var screen := SMITHY_SCENE.instantiate()
	add_child(screen)
	_expect(not screen.get_craft_button(&"common").disabled, "an affordable recipe is open")
	_expect(screen.get_craft_button(&"rare").disabled, "an expensive recipe is closed")
	screen.get_craft_button(&"common").pressed.emit()
	var items := EquipmentInventory.new().items
	_expect(items.size() == 1, "the button crafts an item")
	_expect(screen.get_node("%GoldLabel").text == "Gold: 0", "the gold is updated")
	_expect(screen.get_craft_button(&"common").disabled, "the recipe is closed afterwards")
	_expect(screen.get_upgrade_button(items[0].id).disabled, "no gold, no upgrade")
	screen.free()
	SaveManager.add_gold(PLENTY)
	for id in MATERIALS:
		SavedMaterials.stage(id, PLENTY)
	screen = SMITHY_SCENE.instantiate()
	add_child(screen)
	for level in EquipmentItem.MAX_LEVEL:
		screen.get_upgrade_button(items[0].id).pressed.emit()
	var button: Button = screen.get_upgrade_button(items[0].id)
	_expect(button.disabled and button.text == "Maximal", "the button upgrades to the end")
	screen.free()


func _add_item(smithy: Smithy, rarity: StringName) -> EquipmentItem:
	var catalog := smithy.inventory.catalog
	var forge := EquipmentForge.new(catalog)
	var item := forge.create(catalog.slots[0], catalog.get_rarity(rarity), catalog.sets[0])
	smithy.inventory.add(item)
	return item


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _finish() -> void:
	SaveManager.save_path = SaveManager.DEFAULT_SAVE_PATH
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	if _failures.is_empty():
		print("TEST_SMITHY OK")
	else:
		push_error("TEST_SMITHY FAILED: " + ", ".join(_failures))
