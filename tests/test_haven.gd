extends Node3D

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
	_verify_run_bonuses()
	await _verify_head_start()

	RunManager.abort_run()
	get_tree().paused = false
	_cleanup()
	if _failures == 0:
		print("TEST_HAVEN OK upgrades=12 gold=675 strength=2")
	else:
		push_error("TEST_HAVEN FAILED: %d issue(s)" % _failures)


func _verify_catalog() -> void:
	var catalog: PermanentUpgradeCatalog = _haven.get_catalog()
	_check(catalog.get_definitions().size() == 12, "twelve permanent upgrades")
	_check(_haven.get_building_count() == 6, "six Haven buildings")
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
	_check(
		_haven.get_buy_button(&"strength").text == "Kaufen (100 Gold)", "strength price rises again"
	)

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
		_check(
			is_equal_approx(float(player.get("damage_mult")), 1.24),
			"mage and strength apply damage"
		)
		_check(
			is_equal_approx(float(player.get("max_health")), 95.0),
			"mage and vitality apply max health"
		)
		_check(is_equal_approx(float(player.get("health")), 95.0), "vitality heals to the new max")
		_check(is_equal_approx(float(player.get("move_speed")), 6.12), "agility applies move speed")
		_check(
			is_equal_approx(float(player.get("pickup_radius_mult")), 1.05),
			"magnetism applies pickup radius"
		)
		_check(
			is_equal_approx(float(player.get("rare_drop_mult")), 1.02), "fortune applies rare drop"
		)

	game.queue_free()
	await get_tree().process_frame


func _verify_run_bonuses() -> void:
	SaveManager.reset_progress()
	for id in [&"greed", &"wisdom"]:
		SaveManager.set_permanent_upgrade(id, 10)
	SaveManager.set_permanent_upgrade(&"second_look", 2)
	RunManager.start_run()
	PermanentUpgradeCatalog.new().apply_to_run()
	RunManager.kills = 100
	_check(RunManager.calculate_gold_reward() == 300, "greed 10 pays half more gold")
	RunManager.add_xp(5.0)
	_check(is_equal_approx(RunManager.xp, 6.5), "wisdom 10 gives 30 % more xp")
	_check(RunManager.use_reroll() and RunManager.use_reroll(), "two rerolls can be used")
	_check(not RunManager.use_reroll(), "a third reroll is refused")
	RunManager.start_run()
	_check(RunManager.calculate_gold_reward() == 0, "a new run starts without old bonuses")
	_check(RunManager.get_rerolls_left() == 0, "rerolls do not carry over")


func _verify_head_start() -> void:
	SaveManager.reset_progress()
	SaveManager.add_gold(250)
	var catalog := PermanentUpgradeCatalog.new()
	_check(catalog.buy(&"head_start") and catalog.buy(&"head_start"), "two levels cost 250")
	_check(SaveManager.get_gold() == 0, "start levels cost 100 and 150 gold")

	SaveManager.set_permanent_upgrade(&"second_look", 1)
	var game: Node = load(GAME_SCENE).instantiate()
	add_child(game)
	_check(RunManager.level == 3, "the run starts at level 3")
	_check(RunManager.level_up_active, "the first upgrade choice is open")
	_check(RunManager.pending_level_ups == 1, "a second choice follows")
	_check(catalog.get_level(&"head_start") == 0, "start levels are used up")
	_check(catalog.get_cost(&"head_start") == 100, "the price starts over")
	var screen := game.find_child("LevelUpScreen", true, false)
	var reroll_button := screen.find_child("RerollButton", true, false) as Button
	var first_offers: Array = screen.get("_offers")
	_check(reroll_button.visible and reroll_button.text == "Neue Karten (1)", "one reroll shown")
	reroll_button.pressed.emit()
	_check(screen.get("_offers") != first_offers, "the reroll draws other cards")
	_check(not reroll_button.visible, "the button disappears without rerolls")
	RunManager.abort_run()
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
