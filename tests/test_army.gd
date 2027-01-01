extends Node

const TEST_SAVE := "user://test_army.cfg"
const META := SaveManager.META_SECTION
const BARRACKS := &"barracks"
const SWORDSMAN := &"swordsman"
const ARCHER := &"archer"
const PLENTY := 100000
const SHORTEST_TOUCH := 48.0
const CITY_SCENE := preload("res://scenes/city/city.tscn")
const BARRACKS_SCENE := preload("res://scenes/barracks/barracks.tscn")

var _failures: Array[String] = []
var _saves: int = 0


func _ready() -> void:
	SaveManager.save_path = TEST_SAVE
	SaveManager.game_saved.connect(func() -> void: _saves += 1)
	_check_no_barracks()
	_check_levels()
	_check_price()
	_check_even_split()
	_check_choice()
	_check_growth_keeps_the_choice()
	_check_unknown_troop()
	_check_broken_save()
	_check_troops()
	await _check_city_screen()
	await _check_barracks_screen()
	_finish()


func _open(level: int) -> Army:
	SaveManager.reset_progress()
	_set_level(level)
	return Army.new()


func _set_level(level: int) -> void:
	SavedCity.stage_level(BARRACKS, level)
	SaveManager.save_game()


func _find(army: Army, id: StringName) -> TroopDefinition:
	for troop in army.troops:
		if troop.id == id:
			return troop
	return null


func _count(army: Army, id: StringName) -> int:
	return army.get_count(_find(army, id))


func _check_no_barracks() -> void:
	var army := _open(0)
	_expect(army.get_size() == 0 and army.get_level() == 0, "no barracks, no army")
	for troop in army.troops:
		_expect(army.get_count(troop) == 0, "no %s without barracks" % troop.id)
		_expect(not army.can_add(troop), "nobody to train as %s" % troop.id)
		_expect(not army.add(troop), "nobody becomes %s" % troop.id)


func _check_levels() -> void:
	var last_size := 0
	for level in range(1, 11):
		var army := _open(level)
		_expect(army.get_level() == level, "the army has the level of the barracks")
		_expect(army.get_size() >= last_size, "level %d takes nobody away" % level)
		last_size = army.get_size()
	_expect(_open(1).get_size() == 2, "the army starts with two soldiers")
	_expect(last_size == 8, "a complete army has eight soldiers, not %d" % last_size)


func _check_price() -> void:
	SaveManager.reset_progress()
	var city := City.new()
	var barracks: CityBuildingDefinition = null
	for building in city.buildings:
		if building.id == BARRACKS:
			barracks = building
	_expect(not city.build(barracks), "the barracks are not free")
	SaveManager.add_gold(PLENTY)
	for id in MaterialCatalog.new().definitions:
		SavedMaterials.stage(id.id, PLENTY)
	_expect(city.build(barracks), "the barracks can be built")
	_expect(SaveManager.get_gold() < PLENTY, "they cost gold")
	SaveManager.load_game()
	_expect(Army.new().get_size() == 2, "soldiers are there at once and stay")


func _check_even_split() -> void:
	var army := _open(1)
	_expect(_count(army, SWORDSMAN) == 1 and _count(army, ARCHER) == 1, "one of each at first")
	army = _open(10)
	_expect(_count(army, SWORDSMAN) == 4 and _count(army, ARCHER) == 4, "four of each later")


func _check_choice() -> void:
	var army := _open(1)
	var gold := SaveManager.get_gold()
	_saves = 0
	_expect(army.add(_find(army, ARCHER)), "a swordsman becomes an archer")
	_expect(_saves == 1, "a choice is saved once, not %d times" % _saves)
	_expect(_count(army, SWORDSMAN) == 0 and _count(army, ARCHER) == 2, "the size stays")
	_expect(not army.can_add(_find(army, ARCHER)), "there is nobody left to change")
	_expect(not army.add(_find(army, ARCHER)), "a refused change does nothing")
	SaveManager.load_game()
	army = Army.new()
	_expect(_count(army, SWORDSMAN) == 0 and _count(army, ARCHER) == 2, "the choice is saved")
	army.add(_find(army, SWORDSMAN))
	_expect(_count(army, SWORDSMAN) == 1 and _count(army, ARCHER) == 1, "it can be taken back")
	_expect(SaveManager.get_gold() == gold, "a change is free")


func _check_growth_keeps_the_choice() -> void:
	var army := _open(1)
	army.add(_find(army, ARCHER))
	_set_level(10)
	army = Army.new()
	_expect(_count(army, ARCHER) == 8, "who wants only archers gets only archers")
	army = _open(10)
	for change in 2:
		army.add(_find(army, SWORDSMAN))
	_set_level(4)
	army = Army.new()
	_expect(_count(army, SWORDSMAN) == 3 and _count(army, ARCHER) == 1, "a small army fits too")


func _check_unknown_troop() -> void:
	_open(10)
	_store({"dragon_rider": 3, "swordsman": 6, "archer": 2})
	SaveManager.load_game()
	var army := Army.new()
	_expect(
		_count(army, SWORDSMAN) == 6 and _count(army, ARCHER) == 2, "unknown kinds do not count"
	)
	army.add(_find(army, ARCHER))
	SaveManager.load_game()
	_expect(SaveManager.data["army"].get("dragon_rider") == 3, "but they stay in the save")
	_expect(_count(Army.new(), ARCHER) == 3, "and the choice still works")


func _check_broken_save() -> void:
	for wrong: Variant in [5, [], "x", {"swordsman": -4}, {"swordsman": "x", "archer": []}]:
		_open(10)
		_store(wrong)
		SaveManager.load_game()
		_expect(_count(Army.new(), ARCHER) == 4, "%s becomes an even split" % [wrong])
	_open(10)
	_store({"swordsman": 900000, "archer": 300000})
	SaveManager.load_game()
	_expect(_count(Army.new(), SWORDSMAN) == 6, "too many soldiers are cut down")


func _store(troops: Variant) -> void:
	var file := ConfigFile.new()
	file.load(TEST_SAVE)
	file.set_value(META, "army", troops)
	file.save(TEST_SAVE)


func _check_troops() -> void:
	var army := _open(1)
	_expect(army.troops.size() == 2, "there are two kinds of soldiers")
	var swordsman := _find(army, SWORDSMAN)
	var archer := _find(army, ARCHER)
	_expect(swordsman.get_health(1) > archer.get_health(1), "swordsmen endure more")
	_expect(archer.reach > swordsman.reach, "archers reach further")
	for troop in army.troops:
		_expect(troop.get_damage(10) > troop.get_damage(1), "%s hits harder later" % troop.id)
		_expect(troop.get_health(10) > troop.get_health(1), "%s endures more later" % troop.id)


func _check_city_screen() -> void:
	_open(0)
	var screen := CITY_SCENE.instantiate()
	add_child(screen)
	_expect(screen.get_troops_button(BARRACKS) == null, "no troops without barracks")
	screen.free()
	for building in City.new().buildings:
		SavedCity.stage_level(building.id, 3)
	screen = CITY_SCENE.instantiate()
	add_child(screen)
	await get_tree().process_frame
	await get_tree().process_frame
	var button: Button = screen.get_troops_button(BARRACKS)
	_expect(button != null and button.size.y >= SHORTEST_TOUCH, "the barracks open the troops")
	_expect(screen.get_troops_button(&"sawmill") == null, "other buildings have no troops")
	var scroll := screen.get_node("Margin/Root/Scroll") as ScrollContainer
	var height: float = screen.get_node("%Buildings").size.y
	_expect(height <= scroll.size.y, "the city fits: %d of %d" % [height, scroll.size.y])
	screen.free()


func _check_barracks_screen() -> void:
	_open(4)
	var screen := BARRACKS_SCENE.instantiate()
	add_child(screen)
	await get_tree().process_frame
	var button: Button = screen.get_add_button(ARCHER)
	_expect(button.size.y >= SHORTEST_TOUCH, "the button can be touched")
	_expect(screen.get_count_text(ARCHER) == "2", "the screen counts archers")
	button.pressed.emit()
	_expect(screen.get_count_text(ARCHER) == "3", "the button adds an archer")
	_expect(screen.get_count_text(SWORDSMAN) == "1", "and takes a swordsman")
	screen.get_add_button(ARCHER).pressed.emit()
	_expect(screen.get_add_button(ARCHER).disabled, "the last one cannot be exceeded")
	_expect(not screen.get_add_button(SWORDSMAN).disabled, "the way back is open")
	SaveManager.load_game()
	_expect(_count(Army.new(), ARCHER) == 4, "the buttons save")
	screen.free()


func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures.append(description)


func _finish() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	if _failures.is_empty():
		print("TEST_ARMY OK")
	else:
		push_error("TEST_ARMY FAILED: " + ", ".join(_failures))
	get_tree().quit(0 if _failures.is_empty() else 1)
