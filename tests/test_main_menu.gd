extends Node

const TEST_SAVE_PATH := "user://test_main_menu_save.cfg"
const MAIN_MENU_SCENE := "res://scenes/main_menu/main_menu.tscn"
const MAP_SELECT_SCENE := "res://scenes/map_select/map_select.tscn"
const HAVEN_SCENE := "res://scenes/haven/haven.tscn"
const HEROES_SCENE := "res://scenes/heroes/heroes.tscn"
const EQUIPMENT_SCENE := "res://scenes/equipment/equipment.tscn"
const PETS_SCENE := "res://scenes/pets/pets.tscn"
const QUESTS_SCENE := "res://scenes/quests/quests.tscn"
const SETTINGS_SCENE := "res://scenes/settings/settings.tscn"

var _menu: Control = null
var _failures: int = 0


func _ready() -> void:
	_delete_test_save()
	SaveManager.save_path = TEST_SAVE_PATH
	SaveManager.reset_progress()
	SaveManager.add_gold(123)
	SaveManager.record_run({"time": 300.0, "kills": 10, "level": 7, "gold": 30, "victory": false})

	_menu = load(MAIN_MENU_SCENE).instantiate()
	add_child(_menu)
	await get_tree().process_frame

	_verify_scene_setup()
	_verify_meta_labels()
	_verify_buttons()

	_cleanup()
	if _failures == 0:
		print("TEST_MAIN_MENU OK gold=123 best_level=7")
	else:
		push_error("TEST_MAIN_MENU FAILED: %d issue(s)" % _failures)


func _verify_scene_setup() -> void:
	_check(
		ProjectSettings.get_setting("application/run/main_scene") == MAIN_MENU_SCENE,
		"project main scene is the main menu"
	)
	_check(ResourceLoader.exists(MAP_SELECT_SCENE), "map select scene exists")
	_check(ResourceLoader.exists(HAVEN_SCENE), "haven scene exists")
	_check(ResourceLoader.exists(HEROES_SCENE), "heroes scene exists")
	_check(ResourceLoader.exists(QUESTS_SCENE), "quests scene exists")
	_check(ResourceLoader.exists(SETTINGS_SCENE), "settings scene exists")
	_check(not get_tree().paused, "tree is not paused")


func _verify_meta_labels() -> void:
	_check(_label("GoldLabel") == "Gold: 123", "gold balance is shown")
	_check(_label("BestLevelLabel") == "Bestes Level: 7", "best level is shown")


func _verify_buttons() -> void:
	var play := _place(&"city_gate")
	_check(play != null and play.definition.purpose == "Spielen", "play button")
	_verify_place(&"city_gate", MAP_SELECT_SCENE)
	_verify_place(&"tavern", HEROES_SCENE)
	_verify_place(&"mage_tower", HAVEN_SCENE)
	_verify_place(&"notice_board", QUESTS_SCENE)
	_verify_place(&"forge", EQUIPMENT_SCENE)
	_verify_place(&"kennel", PETS_SCENE)

	var settings := _menu.get_node_or_null("TopBar/Row/SettingsButton") as Button
	_check(settings != null and not settings.disabled, "settings button is enabled")
	_check(
		settings != null and settings.pressed.get_connections().size() > 0,
		"settings button is connected"
	)

	var hint := _menu.get_node_or_null("TopBar/Row/Titles/HintLabel") as Label
	_check(hint != null and hint.text.contains("gespeichert"), "save hint exists")


func _verify_place(id: StringName, scene: String) -> void:
	var place := _place(id)
	_check(place != null and not place.disabled, "%s is enabled" % id)
	_check(place != null and place.pressed.get_connections().size() > 0, "%s is connected" % id)
	_check(place != null and place.definition.target_scene == scene, "%s leads to %s" % [id, scene])


func _cleanup() -> void:
	SaveManager.save_path = SaveManager.DEFAULT_SAVE_PATH
	SaveManager.load_game()
	_delete_test_save()


func _delete_test_save() -> void:
	if FileAccess.file_exists(TEST_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH))


func _label(key: String) -> String:
	var label := _menu.get_node_or_null("TopBar/Row/" + key) as Label
	return label.text if label != null else ""


func _place(id: StringName) -> TownPlace:
	for place: TownPlace in (_menu.get_node("Town") as TownView).get_places():
		if place.definition.id == id:
			return place
	return null


func _check(condition: bool, message: String) -> void:
	if condition:
		return
	_failures += 1
	push_error("TEST_MAIN_MENU: " + message)
