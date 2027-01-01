extends Node

const TEST_SAVE_PATH := "user://test_save_contents.cfg"
const META := SaveManager.META_SECTION
const NEWER_VERSION := 99
const KEPT_GOLD := 777
const PLENTY := 100000
const WRONG_VALUES: Array = [
	[], [[1]], {}, {"a": []}, {"a": {}}, "text", "", 7, -3.5, true, null, Vector2.ONE
]
const WRONG_EQUIPMENT: Array[Dictionary] = [
	{"items": 5, "loadouts": 5, "equipped": 5},
	{"items": [5, {}], "loadouts": {"mage": 5}, "equipped": [5, {}]},
	{"items": {"a": 1}, "loadouts": [], "equipped": {}},
]

var _failures: Array[String] = []
var _saves: int = 0


func _ready() -> void:
	SaveManager.save_path = TEST_SAVE_PATH
	SaveManager.game_saved.connect(func() -> void: _saves += 1)
	_check_newer_save_keeps_its_fields()
	_check_reset_starts_with_the_current_version()
	_check_unknown_equipment_is_kept()
	_check_wrong_types_only_reset_their_own_field()
	_check_wrong_version_loads()
	_check_wrong_equipment_loads()
	_check_old_defence_is_paid_back()
	_check_purchases_are_saved_once()
	_delete_files()
	SaveManager.save_path = SaveManager.DEFAULT_SAVE_PATH
	SaveManager.load_game()
	if _failures.is_empty():
		print("TEST_SAVE_CONTENTS OK")
	else:
		push_error("TEST_SAVE_CONTENTS FAILED: " + ", ".join(_failures))


func _check_newer_save_keeps_its_fields() -> void:
	_store({"version": NEWER_VERSION, "gold": KEPT_GOLD, "future_field": {"runes": [1, 2]}})
	_check(SaveManager.load_game(), "a newer save loads")
	_check(SaveManager.get_gold() == KEPT_GOLD, "a newer save shows its gold")
	SaveManager.add_gold(1)
	SaveManager.load_game()
	SaveManager.add_gold(1)
	var saved := SaveFile.new(TEST_SAVE_PATH).read()
	_check(saved.get_value(META, "version") == NEWER_VERSION, "a newer save keeps its version")
	_check(
		saved.get_value(META, "future_field", "") == {"runes": [1, 2]},
		"a newer save keeps unknown fields"
	)
	_check(saved.get_value(META, "gold") == KEPT_GOLD + 2, "a newer save takes new gold")


func _check_old_defence_is_paid_back() -> void:
	var turret := {"kind": "arrow_tower", "level": 3}
	_store(
		{
			"gold": 10,
			"materials": {"wood": 1},
			"turrets": {"gate_left": turret, "broken": 5},
			"army": {"archer": 2},
			"city_levels": {"barracks": 4, "sawmill": 2},
		}
	)
	SaveManager.load_game()
	SaveManager.save_game()
	SaveManager.load_game()
	_check(SaveManager.get_gold() == 10 + 6 * 40 + 10 * 150, "gold of the defence comes back once")
	_check(SavedMaterials.get_amount(&"wood") == 1 + 6 * 15 + 10 * 24, "wood comes back once")
	_check(SavedMaterials.get_amount(&"leather") == 5, "leather comes back once")
	_check(SavedCity.get_level(&"sawmill") == 2, "other buildings stay")
	_check(SavedCity.get_level(&"barracks") == 0, "the barracks are gone")
	_check(not SaveManager.data.has("turrets"), "the turrets are gone")


func _check_reset_starts_with_the_current_version() -> void:
	SaveManager.reset_progress()
	var saved := SaveFile.new(TEST_SAVE_PATH).read()
	_check(saved.get_value(META, "version") == SaveManager.SAVE_VERSION, "a reset resets version")
	_check(not saved.has_section_key(META, "future_field"), "a reset drops unknown fields")


func _check_unknown_equipment_is_kept() -> void:
	SaveManager.reset_progress()
	var helmet := {"id": 1, "slot": "helmet", "rarity": "rare", "set": "guardian", "stats": {}}
	var bag_helmet := helmet.merged({"id": 2}, true)
	var rune := {"id": 9, "slot": "rune", "power": [1, 2]}
	SaveManager.data["equipment"] = {
		"items": [helmet, bag_helmet, rune, 5],
		"loadouts": {"mage": [1, 9], "druid_of_tomorrow": [2, 9]},
	}
	var inventory := EquipmentInventory.new()
	_check(inventory.items.size() == 1, "unknown items are not shown")
	inventory.unequip(&"mage", &"helmet")
	var saved: Dictionary = SaveManager.data["equipment"]
	_check(rune in saved["items"], "an unknown item is kept")
	_check(5 not in saved["items"], "rubbish is dropped")
	_check(saved["loadouts"].get("mage") == [9], "a known hero keeps an unknown item on")
	_check(saved["loadouts"].get("druid_of_tomorrow") == [2, 9], "an unknown hero keeps the gear")
	inventory.equip(&"mage", _find_item(inventory, 2))
	saved = SaveManager.data["equipment"]
	_check(saved["loadouts"].get("mage") == [2, 9], "a helmet moves to the mage")
	_check(saved["loadouts"].get("druid_of_tomorrow") == [9], "nobody shares a helmet")
	var found := EquipmentItem.from_dictionary(helmet)
	inventory.add(found)
	_check(found.id == 10, "new items never take the id of an unknown one")


func _find_item(inventory: EquipmentInventory, id: int) -> EquipmentItem:
	for item in inventory.items:
		if item.id == id:
			return item
	return null


func _check_wrong_types_only_reset_their_own_field() -> void:
	SaveManager.reset_progress()
	var defaults := SaveManager.data.duplicate(true)
	for key: String in defaults:
		if key == "version":
			continue
		for wrong: Variant in WRONG_VALUES:
			_check_wrong_value(defaults, key, wrong)


func _check_wrong_value(defaults: Dictionary, key: String, wrong: Variant) -> void:
	var witness := "total_kills" if key == "gold" else "gold"
	var values := defaults.duplicate(true)
	values[witness] = KEPT_GOLD
	values[key] = wrong
	_store(values)
	var what := "%s=%s" % [key, var_to_str(wrong)]
	_check(SaveManager.load_game(), what + " loads")
	_check(SaveManager.data.get(witness) == KEPT_GOLD, what + " keeps the other fields")
	_check(typeof(SaveManager.data.get(key)) == typeof(defaults[key]), what + " gets a usable type")


func _check_wrong_version_loads() -> void:
	for wrong: Variant in WRONG_VALUES:
		_store({"version": wrong, "gold": KEPT_GOLD})
		SaveManager.load_game()
		_check(SaveManager.get_gold() == KEPT_GOLD, "version %s keeps gold" % var_to_str(wrong))


func _check_wrong_equipment_loads() -> void:
	for wrong in WRONG_EQUIPMENT:
		_store({"version": SaveManager.SAVE_VERSION, "gold": KEPT_GOLD, "equipment": wrong})
		SaveManager.load_game()
		_check(SaveManager.get_gold() == KEPT_GOLD, "equipment %s keeps gold" % wrong)


func _check_purchases_are_saved_once() -> void:
	SaveManager.reset_progress()
	for key: String in ["gold", "total_kills", "highest_level", "boss_victories"]:
		SaveManager.data[key] = PLENTY
	SaveManager.save_game()

	var haven := PermanentUpgradeCatalog.new()
	var upgrade := haven.get_definitions()[0]
	_check_purchase("upgrade", haven.get_cost(upgrade.id), haven.buy.bind(upgrade.id))
	_check(haven.get_level(upgrade.id) == 1, "the upgrade is still there after loading")

	var heroes := CharacterCatalog.new()
	var knight := heroes.get_definition(&"knight")
	_check_purchase("hero", knight.price, heroes.buy.bind(knight))
	_check(heroes.is_owned(knight), "the hero is still there after loading")

	var pets := PetCatalog.new()
	for pet in pets.definitions:
		if pet.price > 0 and pets.can_buy(pet):
			_check_purchase("pet", pet.price, pets.buy.bind(pet))
			_check(pets.is_owned(pet), "the pet is still there after loading")
			return
	_check(false, "a pet can be bought")


func _check_purchase(what: String, price: int, buy: Callable) -> void:
	var gold := SaveManager.get_gold()
	_saves = 0
	_check(buy.call(), what + " can be bought")
	_check(_saves == 1, "%s: price and purchase take %d saves instead of 1" % [what, _saves])
	SaveManager.load_game()
	_check(SaveManager.get_gold() == gold - price, what + " costs its price")


func _store(values: Dictionary) -> void:
	_delete_files()
	var config := ConfigFile.new()
	for key: String in values:
		config.set_value(META, key, values[key])
	SaveFile.new(TEST_SAVE_PATH).write(config)


func _delete_files() -> void:
	for suffix: String in ["", SaveFile.BACKUP_SUFFIX]:
		if FileAccess.file_exists(TEST_SAVE_PATH + suffix):
			DirAccess.remove_absolute(TEST_SAVE_PATH + suffix)


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)
