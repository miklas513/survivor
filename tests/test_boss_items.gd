extends Node

const TEST_SAVE := "user://test_boss_items.cfg"
const MAGE := &"mage"
const CROWN := &"forest_crown"
const FOREST_KING := &"forest_king"
const SELL_PRICE := 500
const BOSS_ROLLS := 300
const LOOT_ROLLS := 2000
const DROP_TOLERANCE := 0.08
const DOUBLE_TAP_WAIT_MSEC := 450

var _failures: Array[String] = []


func _ready() -> void:
	seed(11)
	SaveManager.save_path = TEST_SAVE
	SaveManager.reset_progress()
	_check_definitions()
	_check_first_drop()
	_check_drop_chances()
	_check_duplicate()
	_check_full_bag()
	_check_best_keeps_worn_treasure()
	_check_selling_and_finding_again()
	_check_old_victories()
	_check_saving()
	_check_damaged_saves()
	_check_random_loot_stays_ordinary()
	_check_lost_effect_warning()
	_check_equipment_screen()
	_check_collection()
	await _check_run()
	_finish()


func _check_definitions() -> void:
	var catalog := EquipmentCatalog.new()
	var boss_maps := MapCatalog.new().definitions.filter(
		func(map: MapDefinition) -> bool: return not map.is_expedition()
	)
	_expect(catalog.uniques.size() == boss_maps.size(), "one treasure per boss map")
	var slots := {}
	var effects := {}
	for map: MapDefinition in boss_maps:
		var unique := catalog.get_unique_of_boss(map.boss_id)
		if unique == null:
			_failures.append("%s has no treasure" % map.boss_id)
			continue
		slots[unique.slot] = true
		effects[unique.effect_scene.resource_path] = true
		var item := unique.create_item()
		_expect(catalog.is_known(item), "%s is valid" % unique.id)
		_expect(catalog.get_slot(unique.slot) != null, "%s has a slot" % unique.id)
		_expect(
			unique.stats.keys().all(
				func(stat: StringName) -> bool: return catalog.get_stat(stat) != null
			),
			"%s has known stats" % unique.id
		)
		_expect(catalog.get_item_name(item) == unique.display_name, "%s has a name" % unique.id)
		_expect(catalog.get_item_icon(item) == unique.icon, "%s has an icon" % unique.id)
		_expect(not unique.flavour.is_empty(), "%s has a flavour line" % unique.id)
	_expect(slots.size() == 6, "every slot has a treasure")
	_expect(effects.size() == 8, "every treasure has its own effect")


func _check_first_drop() -> void:
	SaveManager.reset_progress()
	for unique in EquipmentCatalog.new().uniques:
		var treasure := _roll(unique.boss_id, &"normal")
		_expect(treasure != null and not treasure.is_duplicate, "%s drops at once" % unique.id)
		if treasure != null:
			treasure.hand_over()
	_expect(EquipmentInventory.new().items.size() == 8, "all eight are stored")
	_expect(SaveManager.get_gold() == 0, "nothing is sold")


func _check_drop_chances() -> void:
	var expected := {&"normal": 0.25, &"hard": 0.35, &"nightmare": 0.5}
	SaveManager.reset_progress()
	SaveManager.discover(CROWN)
	var inventory := EquipmentInventory.new()
	for id: StringName in expected:
		var drops := 0
		for i in BOSS_ROLLS:
			drops += 0 if _roll(FOREST_KING, id, inventory) == null else 1
		var share := float(drops) / BOSS_ROLLS
		_expect(absf(share - expected[id]) < DROP_TOLERANCE, "%s drops %.2f" % [id, share])


func _check_duplicate() -> void:
	SaveManager.reset_progress()
	_give(CROWN)
	var inventory := EquipmentInventory.new()
	inventory.equip(MAGE, inventory.items[0])
	var treasure := _roll_until_drop()
	_expect(treasure.is_duplicate, "a worn treasure counts as owned")
	treasure.hand_over()
	_expect(SaveManager.get_gold() == SELL_PRICE, "a duplicate brings gold")
	_expect(EquipmentInventory.new().items.is_empty(), "and is not stored")
	_expect(
		(
			EquipmentCatalog.new().describe_sale(treasure.item)
			== "Hast du schon: für 500 Gold verkauft."
		),
		"the loot display says so"
	)


func _check_full_bag() -> void:
	SaveManager.reset_progress()
	var inventory := EquipmentInventory.new()
	var forge := EquipmentForge.new(inventory.catalog)
	for i in EquipmentInventory.MAX_ITEMS:
		inventory.add(forge.create_random(0))
	_roll(FOREST_KING, &"normal").hand_over()
	SaveManager.load_game()
	var loaded := EquipmentInventory.new()
	_expect(loaded.owns_unique(CROWN), "a full bag still takes a treasure")
	_expect(loaded.items.size() == 61 and SaveManager.get_gold() == 0, "nothing else is sold")


func _check_best_keeps_worn_treasure() -> void:
	SaveManager.reset_progress()
	_give(CROWN)
	var inventory := EquipmentInventory.new()
	inventory.equip(MAGE, inventory.items[0])
	var strong := EquipmentItem.new()
	strong.slot = &"helmet"
	strong.rarity = &"legendary"
	strong.set_id = &"guardian"
	strong.stats = {&"max_health": 500.0}
	inventory.add(strong)
	var best := EquipmentAdvisor.new(inventory).find_best(MAGE)
	_expect(best[&"helmet"].unique_id == CROWN, "the best gear keeps a worn treasure")


func _check_selling_and_finding_again() -> void:
	SaveManager.reset_progress()
	_give(CROWN)
	var inventory := EquipmentInventory.new()
	inventory.sell(inventory.items[0])
	_expect(SaveManager.get_gold() == SELL_PRICE, "a treasure can be sold")
	var treasure := _roll_until_drop()
	_expect(not treasure.is_duplicate, "a sold treasure can drop again")
	treasure.hand_over()
	_expect(EquipmentInventory.new().owns_unique(CROWN), "and is stored again")


func _check_old_victories() -> void:
	SaveManager.reset_progress()
	SaveManager.complete_run({"victory": true, "map": &"cursed_forest", "difficulty_rank": 2})
	SaveManager.stage_quest_progress(&"forest_boss", 1)
	_expect(_roll(FOREST_KING, &"normal") != null, "the next victory of an old save is the first")


func _check_saving() -> void:
	SaveManager.reset_progress()
	_give(CROWN)
	var inventory := EquipmentInventory.new()
	inventory.equip(MAGE, inventory.items[0])
	SaveManager.load_game()
	var worn: EquipmentItem = EquipmentInventory.new().get_worn(MAGE).get(&"helmet")
	_expect(worn != null and worn.unique_id == CROWN, "a worn treasure survives a restart")
	_expect(EquipmentInventory.new().has_found_unique(CROWN), "its discovery survives too")


func _check_damaged_saves() -> void:
	SaveManager.reset_progress()
	var broken := [
		{"id": 1, "unique": "forest_crown"},
		{"id": 2, "unique": "hydra_claws", "slot": 5, "rarity": [], "stats": {"nonsense": "x"}},
		{"id": 3, "unique": "unknown_treasure", "slot": "helmet", "rarity": "unique"},
		{"id": 4, "slot": "helmet", "rarity": "unique", "set": "guardian", "stats": {}},
		{"id": 5, "unique": null, "slot": "helmet"},
	]
	SaveManager.data["equipment"] = {"items": broken, "loadouts": {"mage": [1]}}
	var inventory := EquipmentInventory.new()
	_expect(inventory.get_worn(MAGE).has(&"helmet"), "a worn treasure is repaired")
	_expect(inventory.items.size() == 1, "unknown treasures are dropped")
	var claws := inventory.items[0]
	var expected := inventory.catalog.get_unique(&"hydra_claws")
	_expect(claws.slot == expected.slot and claws.stats == expected.stats, "values are restored")


func _check_random_loot_stays_ordinary() -> void:
	var forge := EquipmentForge.new(EquipmentCatalog.new())
	for i in LOOT_ROLLS:
		var item := forge.create_random(2)
		if item.is_unique() or item.rarity == EquipmentCatalog.UNIQUE_RARITY.id:
			_failures.append("random loot contains a treasure")
			return


func _check_lost_effect_warning() -> void:
	SaveManager.reset_progress()
	_give(CROWN)
	var inventory := EquipmentInventory.new()
	inventory.equip(MAGE, inventory.items[0])
	var other := EquipmentItem.new()
	other.slot = &"helmet"
	other.rarity = &"legendary"
	other.set_id = &"guardian"
	other.stats = {&"max_health": 20.0}
	inventory.add(other)
	var screen := _open_equipment()
	var texts := _get_texts(screen.get_node("%Items"))
	_expect("Ersetzt den Effekt von: Dornenkrone" in texts, "a swap warns about the lost effect")
	screen.free()


func _check_equipment_screen() -> void:
	SaveManager.reset_progress()
	_give(CROWN)
	var screen := _open_equipment()
	var texts := _get_texts(screen.get_node("%Items"))
	var crown := EquipmentCatalog.new().get_unique(CROWN)
	_expect(crown.effect_text in texts, "the effect is explained")
	_expect(not "Ersetzt den Effekt von: Dornenkrone" in texts, "nothing worn, no warning")
	_expect("Einzigartig · Boss: Waldkönig" in texts, "the boss is named")
	var button := screen.get_node("%Items").find_children("*", "ConfirmButton", true, false)[0]
	button.pressed.emit()
	button.pressed.emit()
	_expect(EquipmentInventory.new().owns_unique(CROWN), "a double tap does not sell a treasure")
	_expect(button.text == "Wirklich weg?", "the button asks first")
	OS.delay_msec(DOUBLE_TAP_WAIT_MSEC)
	button.pressed.emit()
	_expect(not EquipmentInventory.new().owns_unique(CROWN), "the second press sells it")
	_expect(SaveManager.get_gold() == SELL_PRICE, "for its price")
	screen.free()


func _check_collection() -> void:
	SaveManager.reset_progress()
	_give(CROWN)
	_give(&"blood_ruby")
	var inventory := EquipmentInventory.new()
	inventory.sell(inventory.items[1])
	var screen := _open_equipment()
	var button: Button = screen.get_node("%TreasureButton")
	_expect(button.text == "Boss-Schätze 2/8", "the button counts the treasures")
	button.pressed.emit()
	var collection: Control = screen.get_node("%BossTreasures")
	_expect(collection.visible, "the collection opens")
	var cards := collection.get_node("%Treasures")
	_expect(cards.get_child_count() == 8, "all treasures are listed")
	_expect("Dornenkrone" in _get_texts(cards.get_node("forest_crown")), "found ones are named")
	_expect("Blutrubin (verkauft)" in _get_texts(cards.get_node("blood_ruby")), "sold ones too")
	_expect(
		_get_texts(cards.get_node("frost_fang")) == ["???", "Verborgen in: Eislande"],
		"unknown ones name the map only"
	)
	collection.get_node("%CloseButton").pressed.emit()
	_expect(not collection.visible, "the collection closes")
	screen.free()


func _check_run() -> void:
	SaveManager.reset_progress()
	_give(&"night_blade")
	var inventory := EquipmentInventory.new()
	inventory.equip(MAGE, inventory.items[0])
	RunManager.map = MapCatalog.new().get_definition(&"poison_swamp")
	var game: Node = load("res://scenes/game/game.tscn").instantiate()
	add_child(game)
	await get_tree().physics_frame
	var player := get_tree().get_first_node_in_group("player")
	_expect(player.has_node("ShadowCall"), "a worn treasure works in the run")
	game.get_node("EnemySpawner").call("_on_boss_died")
	_expect(EquipmentInventory.new().owns_unique(&"hydra_claws"), "the map's boss drops its own")
	RunManager.end_run(true)
	var texts := _get_texts(game.get_node("GameOverScreen/LootPanel"))
	_expect("Hydraklauen" in texts, "the result names the treasure")
	_expect(
		inventory.catalog.get_unique(&"hydra_claws").effect_text in texts, "and explains its effect"
	)
	RunManager.abort_run()
	RunManager.map = MapCatalog.new().get_definition(&"cursed_forest")
	game.free()


func _roll(
	boss_id: StringName,
	difficulty_id: StringName,
	inventory: EquipmentInventory = EquipmentInventory.new()
) -> BossTreasure:
	var difficulty: DifficultyDefinition = load("res://data/difficulties/%s.tres" % difficulty_id)
	return BossTreasure.roll(inventory, boss_id, difficulty)


func _roll_until_drop() -> BossTreasure:
	var inventory := EquipmentInventory.new()
	var treasure: BossTreasure = null
	while treasure == null:
		treasure = _roll(FOREST_KING, &"nightmare", inventory)
	return treasure


func _give(unique_id: StringName) -> void:
	var inventory := EquipmentInventory.new()
	inventory.add(inventory.catalog.get_unique(unique_id).create_item())


func _open_equipment() -> Node:
	var screen: Node = load("res://scenes/equipment/equipment.tscn").instantiate()
	add_child(screen)
	return screen


func _get_texts(node: Node) -> Array:
	return node.find_children("*", "Label", true, false).map(
		func(label: Label) -> String: return label.text
	)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _finish() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	if _failures.is_empty():
		print("TEST_BOSS_ITEMS OK")
	else:
		push_error("TEST_BOSS_ITEMS FAILED: " + ", ".join(_failures))
	get_tree().quit(0 if _failures.is_empty() else 1)
