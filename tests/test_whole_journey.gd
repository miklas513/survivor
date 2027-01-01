extends Node3D

const TEST_SAVE := "user://test_whole_journey.cfg"
const GAME_SCENE := preload("res://scenes/game/game.tscn")
const VALLEY: MapDefinition = preload("res://data/maps/resource_valley.tres")
const CITY_GATE: MapDefinition = preload("res://data/maps/city_gate.tres")
const RICH_HAUL := 3000
const START_GOLD := 60000
const SITE := &"gate_left"
const HERO := &"mage"
const WAVE_TIME := 120.0
const SCREENS: Array[String] = [
	"res://scenes/main_menu/main_menu.tscn",
	"res://scenes/city/city.tscn",
	"res://scenes/barracks/barracks.tscn",
	"res://scenes/market/market.tscn",
	"res://scenes/smithy/smithy.tscn",
	"res://scenes/equipment/equipment.tscn",
	"res://scenes/map_select/map_select.tscn",
]

var _failures: Array[String] = []
var _materials := MaterialCatalog.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	SaveManager.save_path = TEST_SAVE
	SaveManager.reset_progress()
	SaveManager.add_gold(START_GOLD)
	await _gather_in_the_valley()
	_build_the_city()
	_shop_at_the_market()
	_forge_gear_with_runes()
	_prepare_the_defence()
	var progress := _describe_progress()
	SaveManager.load_game()
	_expect(_describe_progress() == progress, "a restart keeps everything")
	_open_all_screens()
	_expect(_describe_progress() == progress, "looking at the screens changes nothing")
	await _defend_the_city()
	_expect(_describe_possessions() == _add_reward(progress), "a defence only adds its reward")
	_finish()


func _start(map: MapDefinition) -> Node:
	RunManager.map = map
	var game := GAME_SCENE.instantiate()
	add_child(game)
	game.process_mode = Node.PROCESS_MODE_PAUSABLE
	await get_tree().process_frame
	return game


func _close(game: Node) -> void:
	RunManager.abort_run()
	get_tree().paused = false
	game.free()
	await get_tree().process_frame


func _gather_in_the_valley() -> void:
	var game := await _start(VALLEY)
	_expect(get_tree().get_nodes_in_group(Soldier.SOLDIER_GROUP).is_empty(), "no army here")
	for material in _materials.definitions:
		get_tree().call_group(MaterialPouch.GROUP, "gather", material.id, RICH_HAUL)
	RunManager.elapsed = VALLEY.expedition_seconds
	await get_tree().process_frame
	await _close(game)
	for material in _materials.definitions:
		var amount := SavedMaterials.get_amount(material.id)
		_expect(amount == RICH_HAUL, "%d %s came home" % [amount, material.id])


func _build_the_city() -> void:
	var city := City.new()
	for building in city.buildings:
		_expect(city.build(building) and city.build(building), "%s is built" % building.id)


func _shop_at_the_market() -> void:
	var market := Market.new(EquipmentInventory.new())
	for offer in market.offers:
		_expect(market.buy(offer), "%s is bought" % offer.title)
	var exchange := MaterialExchange.new()
	var given := _materials.definitions[0]
	var wanted := _materials.definitions[1]
	_expect(exchange.trade(given, wanted, 1), "material is swapped")


func _forge_gear_with_runes() -> void:
	var inventory := EquipmentInventory.new()
	var smithy := Smithy.new(inventory)
	var rune_smith := RuneSmith.new(inventory)
	var recipe := smithy.recipes[1]
	var catalog := inventory.catalog
	var crafted := smithy.craft(recipe, catalog.slots[0], catalog.sets[0])
	var bought := inventory.get_all_items()[0]
	_expect(crafted != null, "gear is crafted")
	_expect(crafted != bought, "the bought gear is still there")
	var rune := rune_smith.runes.definitions[0]
	_expect(rune_smith.craft(rune), "a rune is crafted")
	for item: EquipmentItem in [bought, crafted]:
		_expect(smithy.upgrade(item), "%s is upgraded" % catalog.get_item_name(item))
	var plain := inventory.sum_up({crafted.slot: crafted})
	_expect(rune_smith.insert(crafted, rune, 0), "the rune is inserted")
	_expect(inventory.sum_up({crafted.slot: crafted}) != plain, "the rune strengthens the gear")
	inventory.equip(HERO, crafted)


func _prepare_the_defence() -> void:
	var yard := TurretYard.new()
	_expect(yard.build(SITE, yard.definitions[0]), "a turret is built")
	var army := Army.new()
	_expect(army.get_size() > 0, "the barracks have soldiers")
	_expect(army.add(army.troops[0]), "the army is changed")


func _open_all_screens() -> void:
	for path in SCREENS:
		var screen := (load(path) as PackedScene).instantiate()
		add_child(screen)
		screen.free()


func _defend_the_city() -> void:
	var game := await _start(CITY_GATE)
	var army := Army.new()
	var soldiers := get_tree().get_nodes_in_group(Soldier.SOLDIER_GROUP)
	_expect(soldiers.size() == army.get_size(), "the whole army is at the gate")
	_expect(_count_turrets() == 1, "the turret is at the gate")
	RunManager.elapsed = WAVE_TIME
	await get_tree().physics_frame
	await get_tree().process_frame
	(soldiers[0] as Soldier).take_damage(INF)
	RunManager.end_run(true)
	_expect(RunManager.victory, "the city is saved")
	await _close(game)
	SaveManager.load_game()
	_expect(Army.new().get_size() == army.get_size(), "the fallen soldier is back")


func _count_turrets() -> int:
	return (
		get_tree()
		. get_nodes_in_group(TurretSite.GROUP)
		. filter(func(site: TurretSite) -> bool: return site.get_turret() != null)
		. size()
	)


func _describe_progress() -> Dictionary:
	var progress := _describe_possessions()
	progress["gold"] = SaveManager.get_gold()
	return progress


func _add_reward(progress: Dictionary) -> Dictionary:
	var possessions := progress.duplicate()
	possessions.erase("gold")
	for id in CITY_GATE.victory_materials:
		possessions[id] += CITY_GATE.victory_materials[id]
	return possessions


func _describe_possessions() -> Dictionary:
	var possessions := {}
	for material in _materials.definitions:
		possessions[material.id] = SavedMaterials.get_amount(material.id)
	for rune in RuneCatalog.new().definitions:
		possessions[rune.id] = RunePouch.get_amount(rune.id)
	var city := City.new()
	for building in city.buildings:
		possessions[building.id] = city.get_level(building)
	var army := Army.new()
	for troop in army.troops:
		possessions[troop.id] = army.get_count(troop)
	var inventory := EquipmentInventory.new()
	possessions["gear"] = inventory.get_all_items().map(
		func(item: EquipmentItem) -> Array: return [item.id, item.level, item.runes]
	)
	possessions["worn"] = inventory.describe_gear(HERO)
	possessions["turret"] = TurretYard.new().get_level(SITE)
	possessions["offers"] = Market.new(inventory).offers.map(
		func(offer: MarketOffer) -> Array: return [offer.title, offer.is_bought]
	)
	return possessions


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _finish() -> void:
	RunManager.abort_run()
	SaveManager.save_path = SaveManager.DEFAULT_SAVE_PATH
	DirAccess.remove_absolute(TEST_SAVE)
	DirAccess.remove_absolute(TEST_SAVE + SaveFile.BACKUP_SUFFIX)
	if _failures.is_empty():
		print("TEST_WHOLE_JOURNEY OK")
	else:
		push_error("TEST_WHOLE_JOURNEY FAILED: " + ", ".join(_failures))
