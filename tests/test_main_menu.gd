extends Node

const TEST_SAVE_PATH := "user://test_main_menu_save.cfg"
const MAIN_MENU_SCENE := "res://scenes/main_menu/main_menu.tscn"
const MAP_SELECT_SCENE := "res://scenes/map_select/map_select.tscn"
const HAVEN_SCENE := "res://scenes/haven/haven.tscn"
const HEROES_SCENE := "res://scenes/heroes/heroes.tscn"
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
	var play := _button("PlayButton")
	_check(play != null and play.text == "Spielen", "play button")
	_check(play != null and not play.disabled, "play button is enabled")
	_check(play != null and play.pressed.get_connections().size() > 0, "play button is connected")

	var heroes := _button("HeroesButton")
	_check(heroes != null and not heroes.disabled, "heroes button is enabled")
	_check(
		heroes != null and heroes.pressed.get_connections().size() > 0, "heroes button is connected"
	)

	var upgrades := _button("UpgradesButton")
	_check(upgrades != null and not upgrades.disabled, "upgrades button is enabled")
	_check(
		upgrades != null and upgrades.pressed.get_connections().size() > 0,
		"upgrades button is connected"
	)

	var quests := _button("QuestsButton")
	_check(quests != null and not quests.disabled, "quests button is enabled")
	_check(
		quests != null and quests.pressed.get_connections().size() > 0, "quests button is connected"
	)

	var settings := _button("SettingsButton")
	_check(settings != null and not settings.disabled, "settings button is enabled")
	_check(
		settings != null and settings.pressed.get_connections().size() > 0,
		"settings button is connected"
	)

	var hint := _menu.get_node_or_null("Center/Panel/VBox/HintLabel") as Label
	_check(hint != null and hint.text.contains("gespeichert"), "save hint exists")


func _cleanup() -> void:
	SaveManager.save_path = SaveManager.DEFAULT_SAVE_PATH
	SaveManager.load_game()
	_delete_test_save()


func _delete_test_save() -> void:
	if FileAccess.file_exists(TEST_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH))


func _label(key: String) -> String:
	var label := _menu.get_node_or_null("Center/Panel/VBox/MetaBox/" + key) as Label
	return label.text if label != null else ""


func _button(key: String) -> Button:
	return _menu.get_node_or_null("Center/Panel/VBox/Buttons/" + key) as Button


func _check(condition: bool, message: String) -> void:
	if condition:
		return
	_failures += 1
	push_error("TEST_MAIN_MENU: " + message)
