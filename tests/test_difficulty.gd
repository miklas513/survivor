extends Node

const TEST_SAVE := "user://test_difficulty.cfg"
const FOREST := &"cursed_forest"

var _failures: Array[String] = []
var _catalog := DifficultyCatalog.new()
var _map: MapDefinition = load("res://data/maps/cursed_forest.tres")


func _ready() -> void:
	SaveManager.save_path = TEST_SAVE
	SaveManager.reset_progress()
	RunManager.map = _map
	_check_unlocking()
	_check_map_select()
	await _check_strength()
	await _check_endless()
	_finish()


func _check_unlocking() -> void:
	_expect(_unlocked() == [true, false, false], "only normal is open")
	SaveManager.stage_quest_progress(&"forest_boss", 1)
	_expect(_unlocked() == [true, true, false], "an old victory opens hard")
	SaveManager.complete_run({"victory": true, "map": FOREST, "difficulty_rank": 1})
	_expect(_unlocked() == [true, true, true], "beating hard opens nightmare")
	SaveManager.load_game()
	_expect(SaveManager.get_beaten_difficulties(FOREST) == 2, "victories are saved")


func _unlocked() -> Array:
	return _catalog.definitions.map(
		func(difficulty: DifficultyDefinition) -> bool:
			return _catalog.is_unlocked(difficulty, _map)
	)


func _check_map_select() -> void:
	var screen: Node = load("res://scenes/map_select/map_select.tscn").instantiate()
	add_child(screen)
	var row := screen.find_child("Map_cursed_forest", true, false).find_child(
		"Difficulties", true, false
	)
	_expect(row.get_child_count() == 3, "three difficulty buttons")
	(row.get_child(1) as Button).pressed.emit()
	screen.call("choose", _map)
	_expect(RunManager.difficulty.id == &"hard", "the chosen difficulty is used")
	screen.free()


func _check_strength() -> void:
	RunManager.start_run()
	_expect(is_equal_approx(RunManager.get_health_factor(), 1.5), "hard enemies have more life")
	var player: Node3D = load("res://scenes/player/player.tscn").instantiate()
	add_child(player)
	player.call("take_damage", 10.0)
	_expect(is_equal_approx(player.get("health"), 87.0), "hard enemies hit harder")
	RunManager.kills = 100
	_expect(RunManager.calculate_gold_reward() == 300, "hard pays more gold")
	var boss: Node = load("res://scenes/bosses/forest_king.tscn").instantiate()
	add_child(boss)
	var life: float = boss.get("max_health")
	boss.call("strengthen", 1.5)
	_expect(is_equal_approx(boss.get("health"), life * 1.5), "bosses get stronger")
	boss.free()
	player.free()
	await get_tree().process_frame


func _check_endless() -> void:
	RunManager.difficulty = _catalog.definitions[0]
	var game: Node = load("res://scenes/game/game.tscn").instantiate()
	add_child(game)
	await get_tree().physics_frame
	RunManager.kills = 100
	RunManager.elapsed = 600.0
	RunManager.end_run(true)
	var screen := game.get_node("GameOverScreen") as CanvasLayer
	var button := screen.get_node("Center/Panel/VBox/EndlessButton") as Button
	var gold := SaveManager.get_gold()
	_expect(screen.visible and button.visible, "a victory offers endless mode")
	button.pressed.emit()
	_expect(RunManager.run_active and not get_tree().paused, "the run goes on")
	_expect(not screen.visible, "the result closes")
	RunManager.elapsed = 720.0
	_expect(is_equal_approx(RunManager.get_health_factor(), 1.5625), "enemies grow")
	RunManager.kills = 110
	RunManager.end_run(false)
	_expect(
		SaveManager.get_gold() == gold + 30,
		"only new gold is paid: %d" % [SaveManager.get_gold() - gold]
	)
	_expect(SaveManager.get_total_kills() == 110, "kills count once")
	_expect(SaveManager.get_endless_record(FOREST) == 720, "the record is saved")
	_expect(not button.visible, "endless mode ends with defeat")
	game.free()


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _finish() -> void:
	RunManager.abort_run()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	if _failures.is_empty():
		print("TEST_DIFFICULTY OK")
	else:
		push_error("TEST_DIFFICULTY FAILED: " + ", ".join(_failures))
	get_tree().quit(0 if _failures.is_empty() else 1)
