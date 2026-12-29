extends Node

var _failures := PackedStringArray()
var _game: Node
var _player: Node
var _screen: CanvasLayer


func _ready() -> void:
	SaveManager.save_path = "user://test_maxed_level_up.cfg"
	SaveManager.reset_progress()
	_game = load("res://scenes/game/game.tscn").instantiate()
	add_child(_game)
	await get_tree().physics_frame
	_player = get_tree().get_first_node_in_group("player")
	_screen = _game.get_node("LevelUpScreen")
	_check_normal_level_up()
	_max_everything()
	_check_health()
	_check_gold()
	_check_boss_reward()
	RunManager.abort_run()
	_game.free()
	_finish()


func _check_normal_level_up() -> void:
	_level_up()
	_expect(_get_cards().size() == 3, "open upgrades are still offered")
	_expect(_find_card("Goldschatz") == null, "gold is not offered before everything is maxed")
	_get_cards()[0].pressed.emit()


func _max_everything() -> void:
	var system := _game.get_node("UpgradeSystem")
	while not system.get_offers(1).is_empty():
		system.apply(system.get_offers(1)[0])


func _check_health() -> void:
	var max_health: float = _player.get("max_health")
	_player.set("health", 1.0)
	_level_up()
	_expect(_screen.visible and get_tree().paused, "a maxed hero still gets to choose")
	_expect(_get_cards().size() == 2, "gold and health are offered")
	_expect(
		not _screen.get_node("Center/Panel/VBox/RerollButton").visible, "there is nothing to reroll"
	)
	_find_card("Heiltrank").pressed.emit()
	_expect(_player.get("health") == 31.0, "health heals a flat 30")
	_expect(_player.get("max_health") == max_health, "and leaves the maximum alone")
	_expect(not _screen.visible and not get_tree().paused, "the run goes on")
	_player.set("health", max_health - 1.0)
	_level_up()
	_find_card("Heiltrank").pressed.emit()
	_expect(_player.get("health") == max_health, "healing stops at the maximum")


func _check_gold() -> void:
	_level_up()
	var gold := RunManager.gold
	_find_card("Goldschatz").pressed.emit()
	_expect(RunManager.gold == gold + 25, "gold is added to the run")


func _check_boss_reward() -> void:
	RunManager.grant_boss_reward()
	_expect(_get_cards().size() == 2, "a mini-boss offers the same choice")
	_find_card("Goldschatz").pressed.emit()
	_expect(not get_tree().paused, "the run goes on after the mini-boss")


func _level_up() -> void:
	RunManager.add_level_share(1.0)


func _get_cards() -> Array[Node]:
	return _screen.get_node("Center/Panel/VBox/Cards").get_children().filter(
		func(card: Node) -> bool: return not card.is_queued_for_deletion()
	)


func _find_card(title: String) -> UpgradeCard:
	for card: UpgradeCard in _get_cards():
		if card.get_node("%NameLabel").text == title:
			return card
	return null


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _finish() -> void:
	if _failures.is_empty():
		print("TEST_MAXED_LEVEL_UP OK")
	else:
		push_error("TEST_MAXED_LEVEL_UP FAILED: %s" % ", ".join(_failures))
	get_tree().quit(0 if _failures.is_empty() else 1)
