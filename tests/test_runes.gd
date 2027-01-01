extends Node

const TEST_SAVE := "user://test_runes.cfg"
const SMITHY_SCENE := preload("res://scenes/smithy/smithy.tscn")
const EQUIPMENT_SCENE := "res://scenes/equipment/equipment.tscn"
const PLAYER_SCENE := "res://scenes/player/player.tscn"
const MAGE := &"mage"
const PLENTY := 100000
const KINDS := 6
const TIERS := 3
const FUTURE_RUNE := &"rune_of_tomorrow"

var _failures: Array[String] = []
var _saves: int = 0


func _ready() -> void:
	SaveManager.save_path = TEST_SAVE
	SaveManager.game_saved.connect(func() -> void: _saves += 1)
	_check_data()
	_check_pouch()
	_check_crafting()
	_check_sockets()
	_check_swapping()
	_check_one_kind_per_item()
	_check_taking_out()
	_check_bonus_counts_once()
	_check_hero_gets_the_bonus()
	_check_advisor()
	_check_selling_returns_runes()
	_check_full_bag_returns_runes()
	_check_moving_between_heroes()
	_check_loading()
	_check_unknown_runes()
	_check_broken_saves()
	_check_workshop()
	_check_workshop_with_unknown_rune()
	_check_equipment_screen()
	await _check_layout()
	_finish()


func _start(amount: int) -> RuneSmith:
	SaveManager.reset_progress()
	SaveManager.add_gold(amount)
	for id: StringName in [&"stone", &"crystal"]:
		SavedMaterials.stage(id, amount)
	return RuneSmith.new(EquipmentInventory.new())


func _check_data() -> void:
	var smith := _start(0)
	var catalog := smith.inventory.catalog
	var ids := {}
	_expect(smith.runes.definitions.size() == KINDS * TIERS, "every kind has every tier")
	_expect(smith.runes.get_tiers() == [1, 2, 3], "tiers are in order")
	for tier in smith.runes.get_tiers():
		_expect(smith.runes.get_of_tier(tier).size() == KINDS, "tier %d is complete" % tier)
	for rune in smith.runes.definitions:
		ids[rune.id] = true
		_expect(catalog.get_stat(rune.stat) != null, "%s has a known stat" % rune.id)
		_expect(rune.icon != null and rune.value > 0.0, "%s is usable" % rune.id)
		_expect(rune.gold > 0 and rune.materials.has(&"stone"), "%s costs its share" % rune.id)
		_expect(rune.materials.has(&"crystal") == (rune.tier > 1), "%s and crystal" % rune.id)
		for other in smith.runes.definitions:
			if other.stat == rune.stat and other.tier > rune.tier:
				_expect(other.value > rune.value, "%s beats %s" % [other.id, rune.id])
				_expect(other.gold > rune.gold, "%s costs more than %s" % [other.id, rune.id])
	_expect(ids.size() == KINDS * TIERS, "every rune has its own id")
	for rarity in catalog.rarities:
		var wanted := 1 if rarity.rank < 2 else 2
		_expect(rarity.rune_sockets == wanted, "%s has %d sockets" % [rarity.id, wanted])
	_expect(EquipmentCatalog.UNIQUE_RARITY.rune_sockets == 2, "boss treasures have 2 sockets")


func _check_pouch() -> void:
	_start(0)
	_expect(RunePouch.get_amount(&"power_1") == 0, "the pouch starts empty")
	_expect(not RunePouch.take(&"power_1"), "nothing can be taken from an empty pouch")
	RunePouch.add(&"power_1", 2)
	_expect(RunePouch.take(&"power_1"), "a rune can be taken")
	_expect(RunePouch.get_amount(&"power_1") == 1, "one is left")
	SaveManager.save_game()
	SaveManager.load_game()
	_expect(RunePouch.get_amount(&"power_1") == 1, "the pouch is saved")


func _check_crafting() -> void:
	var smith := _start(0)
	var rune := _get_rune(smith, &"power_2")
	_expect(not smith.craft(rune), "nothing is free")
	_expect(RunePouch.get_amount(rune.id) == 0, "a refused order gives no rune")
	smith = _start(PLENTY)
	_saves = 0
	_expect(smith.craft(rune), "a rune can be crafted")
	_expect(_saves == 1, "price and rune land in the same save")
	SaveManager.load_game()
	_expect(RunePouch.get_amount(rune.id) == 1, "the crafted rune is saved")
	_expect(SaveManager.get_gold() == PLENTY - rune.gold, "it costs gold")
	var stone := SavedMaterials.get_amount(&"stone")
	_expect(stone == PLENTY - rune.materials[&"stone"], "it costs stone")
	SavedCity.stage_level(&"smithy", 10)
	var cheaper := RuneSmith.new(EquipmentInventory.new()).get_price(rune)
	_expect(cheaper.gold == roundi(rune.gold * 0.7), "the smithy of the city makes runes cheaper")


func _check_sockets() -> void:
	var smith := _start(0)
	var item := _add_item(smith, &"common")
	var power := _get_rune(smith, &"power_1")
	_expect(not smith.insert(item, power, 0), "an empty pouch fills no socket")
	RunePouch.add(power.id, 1)
	RunePouch.add(&"life_1", 1)
	_expect(not smith.insert(item, power, 1), "common gear has one socket")
	_expect(not smith.insert(item, power, -1), "there is no socket before the first")
	_expect(not smith.insert(EquipmentItem.new(), power, 0), "foreign items take no rune")
	_saves = 0
	_expect(smith.insert(item, power, 0), "a rune fits")
	_expect(_saves == 1, "pouch and item land in the same save")
	_expect(RunePouch.get_amount(power.id) == 0, "the rune leaves the pouch")
	var epic := _add_item(smith, &"epic")
	RunePouch.add(power.id, 1)
	_expect(smith.insert(epic, power, 1), "the second socket can be used first")
	_expect(smith.insert(epic, _get_rune(smith, &"life_1"), 1), "epic gear has two sockets")
	_expect(epic.runes == [&"power_1", &"life_1"], "both runes are in")


func _check_swapping() -> void:
	var smith := _start(0)
	var item := _add_item(smith, &"legendary")
	_insert(smith, item, &"power_1", 0)
	_insert(smith, item, &"power_3", 0)
	_expect(item.runes == [&"power_3"], "a better rune replaces the old one")
	_expect(RunePouch.get_amount(&"power_1") == 1, "the old rune returns to the pouch")
	_expect(smith.insert(item, _get_rune(smith, &"power_1"), 0), "swapping back works")
	_expect(RunePouch.get_amount(&"power_3") == 1, "the better rune is back as well")
	_expect(SaveManager.get_gold() == 0, "swapping is free")


func _check_one_kind_per_item() -> void:
	var smith := _start(0)
	var item := _add_item(smith, &"legendary")
	_insert(smith, item, &"power_1", 0)
	RunePouch.add(&"power_3", 1)
	RunePouch.add(&"wind_1", 1)
	_expect(not smith.insert(item, _get_rune(smith, &"power_3"), 1), "one kind counts only once")
	_expect(RunePouch.get_amount(&"power_3") == 1, "a refused rune stays in the pouch")
	var choices := smith.get_choices(item, 1)
	_expect(choices == [_get_rune(smith, &"wind_1")], "only fitting runes are offered")
	RunePouch.add(&"power_1", 1)
	var own := smith.get_choices(item, 0)
	_expect(own.size() == 2, "the own socket takes the same kind, but not the same rune")


func _check_taking_out() -> void:
	var smith := _start(0)
	var item := _add_item(smith, &"epic")
	_insert(smith, item, &"power_1", 0)
	_insert(smith, item, &"life_2", 1)
	_expect(not smith.remove(item, 2), "only filled sockets can be emptied")
	_saves = 0
	_expect(smith.remove(item, 0), "a rune can be taken out")
	_expect(_saves == 1, "taking out is saved at once")
	_expect(item.runes == [&"life_2"], "the other rune stays")
	_expect(RunePouch.get_amount(&"power_1") == 1, "the rune is in the pouch")
	_expect(not smith.remove(item, 1), "it cannot be taken out twice")


func _check_bonus_counts_once() -> void:
	var smith := _start(0)
	var catalog := smith.inventory.catalog
	var item := _add_item(smith, &"legendary")
	item.stats = {&"damage_mult": 0.1}
	_insert(smith, item, &"power_3", 0)
	var bonus := _get_rune(smith, &"power_3").value
	_expect(is_equal_approx(item.stats[&"damage_mult"], 0.1), "the own values stay")
	_expect(is_equal_approx(catalog.get_values(item)[&"damage_mult"], 0.1 + bonus), "it adds up")
	for level in EquipmentItem.MAX_LEVEL:
		smith.inventory.raise_level(item)
	var values := catalog.get_values(item)
	_expect(is_equal_approx(values[&"damage_mult"], 0.2 + bonus), "levels do not raise the rune")
	smith.inventory.equip(MAGE, item)
	var loaded := EquipmentInventory.new()
	var total := loaded.get_totals(MAGE)[&"damage_mult"]
	_expect(is_equal_approx(total, 0.2 + bonus), "the total counts it once after loading")
	item.runes = [&"power_3", &"power_2"]
	_expect(is_equal_approx(catalog.get_values(item)[&"damage_mult"], 0.2 + bonus), "no doubles")
	item.runes = [&"life_1", &"wind_1", &"power_3"]
	_expect(catalog.get_active_runes(item).size() == 2, "runes without a socket do nothing")


func _check_hero_gets_the_bonus() -> void:
	var smith := _start(0)
	var item := _add_item(smith, &"epic")
	item.stats = {}
	_insert(smith, item, &"power_3", 0)
	_insert(smith, item, &"life_3", 1)
	smith.inventory.equip(MAGE, item)
	var player := (load(PLAYER_SCENE) as PackedScene).instantiate()
	add_child(player)
	var damage: float = player.damage_mult
	var health: float = player.max_health
	EquipmentInventory.new().apply_to(player, MAGE)
	var power := _get_rune(smith, &"power_3").value
	_expect(is_equal_approx(player.damage_mult, damage + power), "the hero hits harder")
	var life := _get_rune(smith, &"life_3").value
	_expect(is_equal_approx(player.max_health, health + life), "the hero has more health")
	player.free()


func _check_advisor() -> void:
	var smith := _start(0)
	var worn := _add_item(smith, &"common")
	var twin := _add_item(smith, &"common")
	worn.stats = {&"damage_mult": 0.05}
	twin.stats = {&"damage_mult": 0.05}
	smith.inventory.equip(MAGE, worn)
	_insert(smith, twin, &"guard_1", 0)
	var advisor := EquipmentAdvisor.new(smith.inventory)
	_expect(advisor.is_improvement(MAGE, twin), "the comparison counts runes")
	advisor.wear_best(MAGE)
	_expect(smith.inventory.get_worn(MAGE).values() == [twin], "the best gear counts runes")
	var guard := _get_rune(smith, &"guard_1")
	var text := smith.inventory.catalog.describe_rune(guard)
	_expect(text == "+0,4 % Rüstung", "small bonuses are shown, got " + text)


func _check_selling_returns_runes() -> void:
	var smith := _start(0)
	var item := _add_item(smith, &"epic")
	_insert(smith, item, &"power_1", 0)
	_insert(smith, item, &"life_1", 1)
	smith.inventory.sell(item)
	SaveManager.load_game()
	_expect(RunePouch.get_amount(&"power_1") == 1, "selling returns the first rune")
	_expect(RunePouch.get_amount(&"life_1") == 1, "selling returns the second rune")
	_expect(SaveManager.get_gold() == smith.inventory.get_price(item), "the price stays the same")


func _check_full_bag_returns_runes() -> void:
	var smith := _start(0)
	while not smith.inventory.is_full():
		_add_item(smith, &"common")
	var item := _create_item(smith, &"common")
	item.runes = [&"power_1"]
	_expect(not smith.inventory.add(item), "a full bag sells the item")
	SaveManager.load_game()
	_expect(RunePouch.get_amount(&"power_1") == 1, "its rune is kept")


func _check_moving_between_heroes() -> void:
	var smith := _start(0)
	SaveManager.unlock_character(&"knight")
	var item := _add_item(smith, &"common")
	_insert(smith, item, &"power_1", 0)
	smith.inventory.equip(MAGE, item)
	smith.inventory.equip(&"knight", item)
	smith.inventory.unequip(&"knight", item.slot)
	var stored := EquipmentInventory.new().items[0]
	_expect(stored.runes == [&"power_1"], "runes stay in the item when it changes hands")
	_expect(RunePouch.get_amount(&"power_1") == 0, "and are not copied")


func _check_loading() -> void:
	var smith := _start(0)
	_add_item(smith, &"rare")
	var unique := smith.inventory.catalog.uniques[0].create_item()
	smith.inventory.add(unique)
	_insert(smith, unique, &"wind_2", 0)
	SaveManager.load_game()
	var items := EquipmentInventory.new().items
	_expect(items[0].runes.is_empty(), "an item without runes stays empty")
	_expect(items[1].runes == [&"wind_2"], "boss treasures keep their runes")
	SaveManager.data["equipment"]["items"][0].erase("runes")
	SaveManager.data.erase("runes")
	SaveManager.save_game()
	_expect(SaveManager.load_game(), "a save from before the runes loads")
	_expect(RunePouch.get_amount(&"wind_2") == 0, "it starts with an empty pouch")
	_expect(EquipmentInventory.new().items.size() == 2, "it keeps its items")


func _check_unknown_runes() -> void:
	var smith := _start(0)
	var item := _add_item(smith, &"epic")
	item.runes = [FUTURE_RUNE]
	RunePouch.add(FUTURE_RUNE, 3)
	_insert(smith, item, &"power_1", 1)
	SaveManager.load_game()
	var inventory := EquipmentInventory.new()
	var stored := inventory.items[0]
	_expect(stored.runes == [FUTURE_RUNE, &"power_1"], "an unknown rune stays in the item")
	_expect(RunePouch.get_amount(FUTURE_RUNE) == 3, "an unknown rune stays in the pouch")
	_expect(inventory.catalog.get_active_runes(stored).size() == 1, "it has no effect")
	RuneSmith.new(inventory).remove(stored, 0)
	_expect(RunePouch.get_amount(FUTURE_RUNE) == 4, "it can be taken out")


func _check_broken_saves() -> void:
	for broken: Variant in [null, 7, "x", {"a": 1}, [1, null, "", []]]:
		var item := EquipmentItem.from_dictionary({"runes": broken})
		_expect(item.runes.is_empty(), "runes %s are ignored" % var_to_str(broken))
	_start(0)
	SaveManager.data["runes"] = {"power_1": -4, "life_1": "many", "wind_1": 2.0, "guard_1": 1}
	SaveManager.save_game()
	SaveManager.load_game()
	_expect(SaveManager.data["runes"] == {"wind_1": 2, "guard_1": 1}, "broken amounts are dropped")


func _check_workshop() -> void:
	var smith := _start(PLENTY)
	var item := _add_item(smith, &"epic")
	var screen := SMITHY_SCENE.instantiate()
	add_child(screen)
	var workshop: RuneWorkshop = screen.get_node("%RuneWorkshop")
	_expect(not workshop.visible, "the smithy opens with the gear")
	_press_tab(screen, 1)
	_expect(workshop.visible and not screen.get_node("%Columns").visible, "the tab shows runes")
	workshop.get_craft_button(&"power_1").pressed.emit()
	_expect(RunePouch.get_amount(&"power_1") == 1, "the button crafts a rune")
	var gold: String = screen.get_node("%GoldLabel").text
	_expect(gold == "Gold: %d" % SaveManager.get_gold(), "the gold is updated")
	workshop.get_node("%Tiers").get_child(2).pressed.emit()
	workshop.get_craft_button(&"life_3").pressed.emit()
	_expect(RunePouch.get_amount(&"life_3") == 1, "higher tiers can be chosen")
	workshop.get_socket_button(item.id, 0).pressed.emit()
	_expect(workshop.get_insert_button(&"life_3") != null, "the pouch is offered")
	_expect(workshop.get_remove_button() == null, "an empty socket has nothing to take out")
	BackNavigation.go_back()
	_expect(workshop.get_socket_button(item.id, 0) != null, "back returns to the list first")
	workshop.get_socket_button(item.id, 0).pressed.emit()
	workshop.get_insert_button(&"power_1").pressed.emit()
	_expect(_get_stored_runes() == [&"power_1"], "the rune is set in")
	workshop.get_socket_button(item.id, 0).pressed.emit()
	workshop.get_remove_button().pressed.emit()
	_expect(_get_stored_runes().is_empty(), "the rune is taken out")
	workshop.get_insert_button(&"life_3").pressed.emit()
	_expect(_get_stored_runes() == [&"life_3"], "another rune can follow")
	_press_tab(screen, 0)
	screen.get_upgrade_button(item.id).pressed.emit()
	_expect(_get_stored_runes() == [&"life_3"], "upgrading keeps the rune")
	_press_tab(screen, 1)
	_check_poor_workshop(screen)
	screen.free()


func _check_workshop_with_unknown_rune() -> void:
	var smith := _start(0)
	var item := _add_item(smith, &"common")
	smith.inventory.set_runes(item, [&"wind_1", FUTURE_RUNE])
	var screen := SMITHY_SCENE.instantiate()
	add_child(screen)
	_press_tab(screen, 1)
	var workshop: RuneWorkshop = screen.get_node("%RuneWorkshop")
	workshop.get_socket_button(item.id, 1).pressed.emit()
	workshop.get_remove_button().pressed.emit()
	BackNavigation.go_back()
	_expect(_get_stored_runes() == [&"wind_1"], "a rune without a socket can be taken out")
	_expect(RunePouch.get_amount(FUTURE_RUNE) == 1, "an unknown rune returns to the pouch")
	screen.free()


func _check_poor_workshop(screen: Node) -> void:
	var workshop: RuneWorkshop = screen.get_node("%RuneWorkshop")
	SaveManager.stage_spending(SaveManager.get_gold())
	workshop.refresh()
	_expect(workshop.get_craft_button(&"life_3").disabled, "without gold nothing can be crafted")


func _check_equipment_screen() -> void:
	var smith := _start(0)
	var item := _add_item(smith, &"epic")
	_insert(smith, item, &"power_2", 0)
	var screen := (load(EQUIPMENT_SCENE) as PackedScene).instantiate()
	add_child(screen)
	var tags := screen.get_node("%Items").find_children("Runes", "RuneTags", true, false)
	_expect(tags.size() == 1, "an item shows its runes")
	var label: Label = tags[0].find_children("*", "Label", true, false)[0]
	_expect(label.text == "+1,5 % Schaden", "with their bonus, got " + label.text)
	screen.free()


func _check_layout() -> void:
	var smith := _start(PLENTY)
	for rune in smith.runes.definitions:
		RunePouch.add(rune.id, 20)
	for index in 6:
		var item := _add_item(smith, &"legendary")
		_insert(smith, item, &"precision_2", 0)
		_insert(smith, item, &"haste_2", 1)
	for view_size in LayoutCheck.VIEW_SIZES:
		var view := SubViewport.new()
		view.size = view_size
		add_child(view)
		var screen := SMITHY_SCENE.instantiate()
		view.add_child(screen)
		_press_tab(screen, 1)
		await _check_page(screen, view_size)
		screen.get_node("%RuneWorkshop").get_socket_button(1, 0).pressed.emit()
		await _check_page(screen, view_size)
		view.free()


func _check_page(screen: Control, view_size: Vector2i) -> void:
	for frame in 3:
		await get_tree().process_frame
	for part: Control in screen.get_node("Margin/Root").get_children():
		var fits := Rect2(Vector2.ZERO, view_size).encloses(part.get_global_rect())
		_expect(fits, "%s fits at %s" % [part.name, view_size])
	for problem in LayoutCheck.find_problems(screen, view_size):
		_expect(false, "%s at %s" % [problem, view_size])


func _press_tab(screen: Node, index: int) -> void:
	screen.get_node("%Tabs").get_child(index).pressed.emit()


func _get_stored_runes() -> Array[StringName]:
	return EquipmentInventory.new().items[0].runes


func _get_rune(smith: RuneSmith, id: StringName) -> RuneDefinition:
	return smith.runes.get_definition(id)


func _insert(smith: RuneSmith, item: EquipmentItem, id: StringName, socket: int) -> void:
	RunePouch.add(id, 1)
	_expect(smith.insert(item, _get_rune(smith, id), socket), "%s can be set in" % id)


func _add_item(smith: RuneSmith, rarity: StringName) -> EquipmentItem:
	var item := _create_item(smith, rarity)
	smith.inventory.add(item)
	return item


func _create_item(smith: RuneSmith, rarity: StringName) -> EquipmentItem:
	var catalog := smith.inventory.catalog
	var forge := EquipmentForge.new(catalog)
	return forge.create(catalog.slots[0], catalog.get_rarity(rarity), catalog.sets[0])


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _finish() -> void:
	SaveManager.save_path = SaveManager.DEFAULT_SAVE_PATH
	for suffix: String in ["", SaveFile.BACKUP_SUFFIX]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE + suffix))
	if _failures.is_empty():
		print("TEST_RUNES OK")
	else:
		push_error("TEST_RUNES FAILED: " + ", ".join(_failures))
	get_tree().quit(0 if _failures.is_empty() else 1)
