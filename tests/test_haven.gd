extends Node3D
## Headless test for the Haven: prices, purchases, persistence and run-start bonuses.

const TEST_SAVE_PATH := "user://test_haven_save.cfg"
const HAVEN_SCENE := "res://scenes/haven/haven.tscn"
const GAME_SCENE := "res://scenes/game/game.tscn"

var _haven: Control = null
var _failures: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_delete_test_save()
	SaveManager.save_path = TEST_SAVE_PATH
	SaveManager.reset_progress()
	SaveManager.add_gold(1000)

	_haven = load(HAVEN_SCENE).instantiate()
	add_child(_haven)
	await get_tree().process_frame

	_verify_catalog()
	_verify_purchases()
	_verify_persistence()
	await _verify_run_start_bonuses()

	RunManager.abort_run()
	get_tree().paused = false
	_cleanup()
	if _failures == 0:
		print("TEST_HAVEN OK upgrades=5 gold=675 strength=2")
	else:
		push_error("TEST_HAVEN FAILED: %d issue(s)" % _failures)


func _verify_catalog() -> void:
	var catalog: PermanentUpgradeCatalog = _haven.get_catalog()
	_check(catalog.get_definitions().size() == 5, "five permanent upgrades")
	_check(_haven.get_building_count() == 5, "five Haven buildings")
	_check(_label("Margin/Root/Header/GoldLabel") == "Gold: 1000", "initial gold label")

	var expected := [&"strength", &"vitality", &"agility", &"fortune", &"magnetism"]
	for id in expected:
		_check(catalog.get_definition(id) != null, String(id) + " definition exists")
		_check(_haven.get_level_label(id) != null, String(id) + " level label exists")
		_check(_haven.get_buy_button(id) != null, String(id) + " buy button exists")

	_check(catalog.get_cost(&"strength") == 50, "strength starts at 50 gold")
	_check(_haven.get_level_label(&"strength").text == "Stufe 0/10", "strength starts at level 0")
	_check(_haven.get_buy_button(&"strength").text == "Kaufen (50 Gold)", "strength buy label")


func _verify_purchases() -> void:
	var strength_button: Button = _haven.get_buy_button(&"strength")
	strength_button.pressed.emit()
	_check(SaveManager.get_gold() == 950, "first strength purchase costs 50")
	_check(SaveManager.get_permanent_upgrade(&"strength") == 1, "strength reaches level 1")
	_check(_haven.get_buy_button(&"strength").text == "Kaufen (75 Gold)", "strength price rises")

	strength_button.pressed.emit()
	_check(SaveManager.get_gold() == 875, "second strength purchase costs 75")
	_check(SaveManager.get_permanent_upgrade(&"strength") == 2, "strength reaches level 2")
	_check(_haven.get_level_label(&"strength").text == "Stufe 2/10", "strength level label updates")
	_check(_haven.get_buy_button(&"strength").text == "Kaufen (100 Gold)", "strength price rises again")

	for id in [&"vitality", &"agility", &"fortune", &"magnetism"]:
		_haven.get_buy_button(id).pressed.emit()
		_check(SaveManager.get_permanent_upgrade(id) == 1, String(id) + " reaches level 1")

	_check(SaveManager.get_gold() == 675, "total gold after five purchases")
	_check(_label("Margin/Root/Header/GoldLabel") == "Gold: 675", "gold label updates")


func _verify_persistence() -> void:
	SaveManager.data["gold"] = 0
	SaveManager.data["permanent_upgrades"] = {}
	SaveManager.load_game()

	_check(SaveManager.get_gold() == 675, "gold persists")
	_check(SaveManager.get_permanent_upgrade(&"strength") == 2, "strength level persists")
	for id in [&"vitality", &"agility", &"fortune", &"magnetism"]:
		_check(SaveManager.get_permanent_upgrade(id) == 1, String(id) + " level persists")


func _verify_run_start_bonuses() -> void:
	var game = load(GAME_SCENE).instantiate()
	add_child(game)
	await get_tree().process_frame

	var player := get_tree().get_first_node_in_group("player")
	_check(player != null, "game spawns a player")
	if player != null:
		_check(is_equal_approx(float(player.get("damage_mult")), 1.24), "mage and strength apply damage")
		_check(is_equal_approx(float(player.get("max_health")), 95.0), "mage and vitality apply max health")
		_check(is_equal_approx(float(player.get("health")), 95.0), "vitality heals to the new max")
		_check(is_equal_approx(float(player.get("move_speed")), 6.12), "agility applies move speed")
		_check(is_equal_approx(float(player.get("pickup_radius_mult")), 1.05), "magnetism applies pickup radius")
		_check(is_equal_approx(float(player.get("rare_drop_mult")), 1.02), "fortune applies rare drop")

	game.queue_free()
	await get_tree().process_frame


func _cleanup() -> void:
	SaveManager.save_path = SaveManager.DEFAULT_SAVE_PATH
	SaveManager.load_game()
	_delete_test_save()


func _delete_test_save() -> void:
	if FileAccess.file_exists(TEST_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH))


func _label(path: String) -> String:
	var node := _haven.get_node_or_null(path) as Label
	return node.text if node != null else ""


func _check(condition: bool, message: String) -> void:
	if condition:
		return
	_failures += 1
	push_error("TEST_HAVEN: " + message)
