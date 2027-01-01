extends Node

const TEST_SAVE := "user://test_city.cfg"
const CITY_SCENE := preload("res://scenes/city/city.tscn")
const MATERIALS: Array[StringName] = [&"wood", &"stone", &"ore", &"leather", &"herbs", &"crystal"]
const PLENTY := 100000
const START := 1_800_000_000
const HOUR := 3600

var _failures: Array[String] = []
var _now: int = START


func _ready() -> void:
	SaveManager.save_path = TEST_SAVE
	_check_empty_city()
	_check_building()
	_check_work_while_away()
	_check_nothing_is_lost()
	_check_full_storage()
	_check_storehouse()
	_check_rebuilding_keeps_goods()
	_check_changed_clock()
	_check_smithy_discount()
	_check_last_level()
	_check_broken_save()
	_check_screen()
	_finish()


func _start(amount: int) -> City:
	SaveManager.reset_progress()
	SaveManager.add_gold(amount)
	for id in MATERIALS:
		SaveManager.stage_material(id, amount)
	_now = START
	return _open_city()


func _open_city() -> City:
	return City.new(func() -> float: return float(_now))


func _find(city: City, id: StringName) -> CityBuildingDefinition:
	for building in city.buildings:
		if building.id == id:
			return building
	return null


func _check_empty_city() -> void:
	var city := _start(0)
	_expect(city.buildings.size() == 5, "the city has five buildings")
	_now += 100 * HOUR
	_expect(city.collect_all().is_empty(), "nothing is made without buildings")
	_expect(not city.is_worth_collecting(), "an empty city does not call")
	_expect(not city.build(_find(city, &"sawmill")), "building is not free")
	_expect(city.get_level(_find(city, &"sawmill")) == 0, "a refused order builds nothing")


func _check_building() -> void:
	var city := _start(100)
	var sawmill := _find(city, &"sawmill")
	var price := city.get_price(sawmill)
	_expect(city.build(sawmill), "the sawmill can be built")
	_expect(SaveManager.get_gold() == 100 - price.gold, "building costs gold")
	var wood := 100 - price.materials[&"wood"]
	_expect(SaveManager.get_material(&"wood") == wood, "building costs wood")
	var stone := 100 - price.materials[&"stone"]
	_expect(SaveManager.get_material(&"stone") == stone, "building costs stone")
	SaveManager.load_game()
	_expect(_open_city().get_level(sawmill) == 1, "buildings are saved")
	_expect(city.get_waiting(sawmill) == 0, "a new building starts with an empty store")


func _check_work_while_away() -> void:
	var city := _start(1000)
	var sawmill := _find(city, &"sawmill")
	city.build(sawmill)
	var wood := SaveManager.get_material(&"wood")
	var made := sawmill.hourly_amount_per_level * 2
	SaveManager.load_game()
	_now += 2 * HOUR
	city = _open_city()
	_expect(city.get_waiting(sawmill) == made, "two hours of wood are ready")
	var goods: Dictionary[StringName, int] = {&"wood": made}
	_expect(city.collect_all() == goods, "it is collected")
	_expect(SaveManager.get_material(&"wood") == wood + made, "collected wood is added")
	_expect(city.collect_all().is_empty(), "goods are collected only once")
	SaveManager.load_game()
	_expect(SaveManager.get_material(&"wood") == wood + made, "collected wood is saved")
	_expect(_open_city().get_waiting(sawmill) == 0, "the empty store is saved")


func _check_nothing_is_lost() -> void:
	var city := _start(1000)
	var sawmill := _find(city, &"sawmill")
	city.build(sawmill)
	var wood := SaveManager.get_material(&"wood")
	for visit in 12:
		_now += 15 * 60
		city.collect_all()
	var made := sawmill.hourly_amount_per_level * 3
	_expect(SaveManager.get_material(&"wood") == wood + made, "collecting often loses nothing")


func _check_full_storage() -> void:
	var city := _start(1000)
	var sawmill := _find(city, &"sawmill")
	var rate := sawmill.hourly_amount_per_level
	city.build(sawmill)
	_now += HOUR
	_expect(not city.is_worth_collecting(), "the town does not call too early")
	_now += HOUR
	_expect(city.is_worth_collecting(), "the town calls for a quarter of the store")
	_now += 100 * HOUR
	_expect(city.get_waiting(sawmill) == rate * 8, "the store holds eight hours of work")
	city.collect_all()
	_expect(city.get_waiting(sawmill) == 0, "a full store is emptied")
	_now += HOUR
	_expect(city.get_waiting(sawmill) == rate, "work goes on after collecting")


func _check_storehouse() -> void:
	var city := _start(1000)
	var mine := _find(city, &"mine")
	city.build(mine)
	var storehouse := _find(city, &"storehouse")
	city.build(storehouse)
	var hours := City.BASE_STORAGE_HOURS + storehouse.storage_hours_per_level
	_now += 100 * HOUR
	var room := roundi(mine.hourly_amount_per_level * hours)
	_expect(city.get_waiting(mine) == room, "the storehouse makes more room")


func _check_rebuilding_keeps_goods() -> void:
	var city := _start(1000)
	var quarry := _find(city, &"quarry")
	city.build(quarry)
	var price := city.get_price(quarry)
	_now += 2 * HOUR
	var stone := SaveManager.get_material(&"stone")
	city.build(quarry)
	var made := quarry.hourly_amount_per_level * 2
	var expected := stone + made - price.materials[&"stone"]
	_expect(SaveManager.get_material(&"stone") == expected, "finished goods are kept")
	_now += HOUR
	_expect(city.get_waiting(quarry) == made, "level two works twice as fast")


func _check_changed_clock() -> void:
	var city := _start(1000)
	var sawmill := _find(city, &"sawmill")
	city.build(sawmill)
	_now -= 1000 * HOUR
	_expect(city.get_waiting(sawmill) == 0, "a clock set back makes nothing")
	city = _open_city()
	_now += HOUR
	_expect(city.get_waiting(sawmill) == sawmill.hourly_amount_per_level, "work goes on later")


func _check_smithy_discount() -> void:
	var city := _start(PLENTY)
	var building := _find(city, &"smithy")
	for level in building.max_level:
		city.build(building)
	_expect(is_equal_approx(city.get_smithy_discount(), 0.3), "the forge saves up to 30 percent")
	var smithy := Smithy.new(EquipmentInventory.new())
	var catalog := smithy.inventory.catalog
	var gold := SaveManager.get_gold()
	var recipe := smithy.recipes[0]
	var item := smithy.craft(recipe, catalog.slots[0], catalog.sets[0])
	_expect(SaveManager.get_gold() == gold - roundi(recipe.gold * 0.7), "crafting is cheaper")
	var full_price := Smithy.UPGRADE_PRICE.gold_per_level
	_expect(smithy.get_upgrade_price(item).gold == roundi(full_price * 0.7), "upgrading is cheaper")


func _check_last_level() -> void:
	var city := _start(PLENTY)
	for building in city.buildings:
		while city.build(building):
			pass
		_expect(city.is_complete(building), "%s can be completed" % building.id)
	var gold := SaveManager.get_gold()
	_expect(not city.build(city.buildings[0]), "a complete building stays as it is")
	_expect(SaveManager.get_gold() == gold, "and costs nothing more")


func _check_broken_save() -> void:
	_start(0)
	SaveManager.data["city_levels"] = {"sawmill": 99, "mine": -3}
	SaveManager.data["city_collections"] = "broken"
	SaveManager.save_game()
	SaveManager.load_game()
	var city := _open_city()
	_expect(city.get_level(_find(city, &"sawmill")) == 10, "levels are limited")
	_expect(city.get_level(_find(city, &"mine")) == 0, "negative levels are ignored")


func _check_screen() -> void:
	var city := _start(1000)
	var sawmill := _find(city, &"sawmill")
	var gold := 1000 - city.get_price(sawmill).gold
	var made := sawmill.hourly_amount_per_level * 2
	var screen := CITY_SCENE.instantiate()
	add_child(screen)
	var collect := screen.get_node("%CollectButton") as Button
	_expect(collect.disabled, "there is nothing to collect at first")
	screen.get_build_button(&"sawmill").pressed.emit()
	_expect(SaveManager.get_city_level(&"sawmill") == 1, "the button builds")
	_expect(screen.get_node("%GoldLabel").text == "Gold: %d" % gold, "the gold is updated")
	screen.free()
	SaveManager.stage_city_collection(
		&"sawmill", int(Time.get_unix_time_from_system()) - 2 * HOUR - 60
	)
	screen = CITY_SCENE.instantiate()
	add_child(screen)
	collect = screen.get_node("%CollectButton") as Button
	_expect(not collect.disabled, "goods can be collected")
	var wood := SaveManager.get_material(&"wood")
	collect.pressed.emit()
	_expect(SaveManager.get_material(&"wood") == wood + made, "the button collects")
	var message := "Eingesammelt: %d Holz" % made
	_expect(screen.get_node("%MessageLabel").text == message, "and says so")
	_expect(screen.get_build_button(&"smithy").disabled == false, "the forge is affordable")
	screen.free()


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _finish() -> void:
	SaveManager.save_path = SaveManager.DEFAULT_SAVE_PATH
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	if _failures.is_empty():
		print("TEST_CITY OK")
	else:
		push_error("TEST_CITY FAILED: " + ", ".join(_failures))
