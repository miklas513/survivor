extends Node

const TEST_SAVE := "user://test_visible_gear.cfg"
const MAGE := &"mage"
const KNIGHT := &"knight"
const GEAR_REACH := 0.25
const BADGE_PATH := "Center/Panel/VBox/Buttons/EquipmentButton/NewItemsBadge"

var _failures: Array[String] = []
var _catalog := EquipmentCatalog.new()


func _ready() -> void:
	SaveManager.save_path = TEST_SAVE
	SaveManager.reset_progress()
	SaveManager.unlock_character(KNIGHT)
	_check_gear_of_every_hero()
	_check_colors()
	_check_body_carries_gear()
	_check_new_items()
	_check_menu_badge()
	_check_comparison()
	_check_best_equipment()
	_check_best_set()
	_check_screen()
	await _check_run()
	_finish()


func _check_gear_of_every_hero() -> void:
	var outfit := HeroOutfit.new(_catalog)
	for hero in CharacterCatalog.new().get_definitions():
		var slots := range(hero.gear.get_surface_count()).map(
			func(surface: int) -> String: return hero.gear.surface_get_name(surface)
		)
		for slot in _catalog.slots:
			_expect(String(slot.id) in slots, "%s shows %s" % [hero.id, slot.id])
		var full := outfit.create_mesh(hero.gear, _create_set(&"legendary", 0))
		_expect(full.get_surface_count() == 1, "%s draws all gear in one call" % hero.id)
		var room := hero.model.get_aabb().grow(GEAR_REACH)
		_expect(room.encloses(full.get_aabb()), "gear fits %s" % hero.id)
		_expect(full.get_aabb().position.y > -0.01, "gear of %s is above ground" % hero.id)
		var none := outfit.create_mesh(hero.gear, {} as Dictionary[StringName, EquipmentItem])
		_expect(none.get_surface_count() == 0, "%s without items shows no gear" % hero.id)


func _check_colors() -> void:
	var common := _average_brightness(_create_set(&"common", 0))
	var legendary := _average_brightness(_create_set(&"legendary", 0))
	_expect(legendary > common, "rare gear is brighter")
	var item := _create(&"chest", &"common", 1)
	_expect(_catalog.get_accent_color(item) == _catalog.sets[1].accent_color, "sets have a colour")


func _average_brightness(worn: Dictionary[StringName, EquipmentItem]) -> float:
	var hero := CharacterCatalog.new().get_definition(MAGE)
	var mesh := HeroOutfit.new(_catalog).create_mesh(hero.gear, worn)
	var colors: PackedColorArray = mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	var sum := 0.0
	for color in colors:
		sum += color.v
	return sum / colors.size()


func _check_body_carries_gear() -> void:
	var body := CreatureBody.new()
	add_child(body)
	body.wear(BoxMesh.new())
	body.start_flash()
	body.walk(0.4)
	for parameter: StringName in [&"flash", &"walk_phase"]:
		_expect(
			(
				body.get_gear().get_instance_shader_parameter(parameter)
				== body.get_instance_shader_parameter(parameter)
			),
			"gear follows %s" % parameter
		)
	body.free()


func _check_new_items() -> void:
	SaveManager.data["equipment"] = {
		"items": [_create(&"chest", &"common", 0).to_dictionary()], "loadouts": {}
	}
	SaveManager.data["equipment"]["items"][0].erase("new")
	var inventory := EquipmentInventory.new()
	_expect(inventory.items.size() == 1, "items of old saves are kept")
	_expect(inventory.get_new_items().is_empty(), "items of old saves are not new")
	inventory.add(_create(&"helmet", &"rare", 0))
	SaveManager.load_game()
	inventory = EquipmentInventory.new()
	_expect(inventory.get_new_items().size() == 1, "a new item stays new after a restart")


func _check_menu_badge() -> void:
	_expect(_read_badge() == "1 neu", "the menu counts new items")
	EquipmentInventory.new().mark_all_seen()
	SaveManager.load_game()
	_expect(_read_badge() == "", "seen items leave no badge")


func _read_badge() -> String:
	var menu: Node = load("res://scenes/main_menu/main_menu.tscn").instantiate()
	add_child(menu)
	var badge: CountBadge = menu.get_node(BADGE_PATH)
	var text: String = badge.get_child(0).text if badge.visible else ""
	menu.free()
	return text


func _check_comparison() -> void:
	var inventory := _start_inventory()
	var worn := _create_with(&"chest", 0, {&"damage_mult": 0.05, &"armor": 0.02})
	var other := _create_with(&"chest", 1, {&"damage_mult": 0.08, &"max_health": 10.0})
	inventory.add(worn)
	inventory.add(other)
	inventory.equip(MAGE, worn)
	var advisor := EquipmentAdvisor.new(inventory)
	var changes := advisor.get_changes(MAGE, other)
	_expect(is_equal_approx(changes[&"damage_mult"], 0.03), "gained damage is shown")
	_expect(is_equal_approx(changes[&"armor"], -0.02), "lost armour is shown")
	_expect(is_equal_approx(changes[&"max_health"], 10.0), "new health is shown")
	_expect(advisor.is_improvement(MAGE, other), "the better item is recommended")
	_expect(
		_catalog.get_stat(&"armor").describe_change(-0.02) == "−2 % Rüstung", "losses read well"
	)
	_expect(inventory.get_worn(MAGE)[&"chest"] == worn, "comparing changes nothing")


func _check_best_equipment() -> void:
	var inventory := _start_inventory()
	var knights := _create_with(&"helmet", 2, {&"damage_mult": 0.5})
	var weak := _create_with(&"helmet", 0, {&"damage_mult": 0.03})
	var strong := _create_with(&"helmet", 1, {&"damage_mult": 0.07})
	var boots := _create_with(&"boots", 3, {&"move_speed": 0.03})
	for item: EquipmentItem in [knights, weak, strong, boots]:
		inventory.add(item)
	inventory.equip(KNIGHT, knights)
	inventory.equip(MAGE, weak)
	var advisor := EquipmentAdvisor.new(inventory)
	advisor.wear_best(MAGE)
	_expect(inventory.get_worn(MAGE).get(&"helmet") == strong, "the best helmet is worn")
	_expect(inventory.get_worn(MAGE).get(&"boots") == boots, "empty slots are filled")
	_expect(inventory.get_worn(KNIGHT)[&"helmet"] == knights, "other heroes keep their items")
	_expect(not advisor.has_better(MAGE), "there is nothing left to improve")
	for item in inventory.items:
		_expect(not advisor.is_improvement(MAGE, item), "no bag item is better afterwards")


func _check_best_set() -> void:
	var inventory := _start_inventory()
	var guardian := _find_set_index(&"guardian")
	for slot: StringName in [&"helmet", &"chest"]:
		inventory.add(_create_with(slot, (guardian + 1) % 4, {&"damage_mult": 0.05}))
		inventory.add(_create_with(slot, guardian, {&"damage_mult": 0.04}))
	inventory.items[2].set_id = _catalog.sets[(guardian + 2) % 4].id
	EquipmentAdvisor.new(inventory).wear_best(MAGE)
	_expect(inventory.count_pieces(MAGE, &"guardian") == 2, "a set bonus can beat single items")


func _find_set_index(id: StringName) -> int:
	return _catalog.sets.find_custom(
		func(definition: EquipmentSetDefinition) -> bool: return definition.id == id
	)


func _check_screen() -> void:
	var inventory := _start_inventory()
	inventory.add(_create(&"gloves", &"rare", 0))
	var screen := _open_screen()
	var card := screen.get_node("%Items").get_child(0)
	_expect(card.find_children("Comparison", "", true, false).size() == 1, "items are compared")
	_expect(_has_text(card, "Neu"), "new items are marked")
	var best: Button = screen.get_node("%BestButton")
	_expect(not best.disabled, "better gear can be put on")
	best.pressed.emit()
	_expect(best.disabled, "the button rests when nothing is better")
	var gear: MeshInstance3D = screen.get_node("%HeroPreview").get_body().get_gear()
	_expect(gear.mesh.get_surface_count() == 1, "the preview wears the item")
	screen.free()
	inventory = EquipmentInventory.new()
	_expect(inventory.get_worn(MAGE).size() == 1, "the item is worn")
	_expect(inventory.get_new_items().is_empty(), "looking at the screen is enough")


func _open_screen() -> Node:
	var screen: Node = load("res://scenes/equipment/equipment.tscn").instantiate()
	add_child(screen)
	return screen


func _has_text(node: Node, text: String) -> bool:
	return node.find_children("*", "Label", true, false).any(
		func(label: Label) -> bool: return label.text == text
	)


func _check_run() -> void:
	var game: Node = load("res://scenes/game/game.tscn").instantiate()
	add_child(game)
	await get_tree().physics_frame
	var gear: MeshInstance3D = game.get_node("Player/Body").get_gear()
	_expect(gear.mesh.get_surface_count() == 1, "the hero wears the item in the run")
	var spawner := game.get_node("EnemySpawner")
	spawner.call("_spawn_miniboss")
	spawner.set("boss_scene", load("res://scenes/bosses/forest_king.tscn"))
	spawner.call("_spawn_boss")
	var loot := game.get_node("BossLoot")
	spawner.get("_miniboss").call("take_damage", INF)
	_expect(EquipmentInventory.new().items.size() == 1, "the item is saved at once")
	_expect(not loot.call("is_presenting"), "a mini-boss never delays a result")
	var screen: CanvasLayer = game.get_node("GameOverScreen")
	spawner.get("_boss").call("take_damage", INF)
	_expect(loot.call("get_found_items").size() == 3, "all three items are listed")
	_expect(not screen.visible, "the item falls before the result appears")
	await loot.presented
	await get_tree().process_frame
	_expect(screen.visible, "the result follows")
	_expect(game.get_node("BossLoot/LootBanner/Cards").get_child_count() > 0, "a banner names it")
	var panel: LootPanel = screen.get_node("LootPanel")
	_expect(panel.visible and panel.get_node("%Items").get_child_count() == 3, "loot is listed")
	var button: Button = panel.get_node("%EquipmentButton")
	_expect(button.pressed.get_connections().size() > 0, "a button leads to the equipment")
	RunManager.abort_run()
	game.free()


func _start_inventory() -> EquipmentInventory:
	SaveManager.data["equipment"] = {}
	return EquipmentInventory.new()


func _create_set(rarity: StringName, set_index: int) -> Dictionary[StringName, EquipmentItem]:
	var worn: Dictionary[StringName, EquipmentItem] = {}
	for slot in _catalog.slots:
		worn[slot.id] = _create(slot.id, rarity, set_index)
	return worn


func _create(slot: StringName, rarity: StringName, set_index: int) -> EquipmentItem:
	return EquipmentForge.new(_catalog).create(
		_catalog.get_slot(slot), _catalog.get_rarity(rarity), _catalog.sets[set_index]
	)


func _create_with(slot: StringName, set_index: int, stats: Dictionary) -> EquipmentItem:
	var item := _create(slot, &"common", set_index)
	item.stats.clear()
	item.stats.assign(stats)
	return item


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _finish() -> void:
	get_tree().paused = false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	if _failures.is_empty():
		print("TEST_VISIBLE_GEAR OK")
	else:
		push_error("TEST_VISIBLE_GEAR FAILED: " + ", ".join(_failures))
	get_tree().quit(0 if _failures.is_empty() else 1)
