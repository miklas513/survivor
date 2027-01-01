extends Node3D

const TEST_SAVE := "user://test_expedition.cfg"
const GAME_SCENE := preload("res://scenes/game/game.tscn")
const VALLEY: MapDefinition = preload("res://data/maps/resource_valley.tres")
const MINIBOSS_TIME := 225.0
const RESULT := "GameOverScreen/Center/Panel/VBox/"
const FOREST: MapDefinition = preload("res://data/maps/cursed_forest.tres")

var _failures: Array[String] = []


func _ready() -> void:
	SaveManager.save_path = TEST_SAVE
	await _check_expedition(true)
	await _check_expedition(false)
	_check_boss_maps_hide_the_counter()
	_finish()


func _check_expedition(survives: bool) -> void:
	SaveManager.reset_progress()
	RunManager.map = VALLEY
	var game := GAME_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var counter := game.get_node("HUD/MaterialCounter") as Control
	_expect(counter.visible, "the valley shows the gathered material")
	RunManager.elapsed = MINIBOSS_TIME
	await get_tree().process_frame
	await get_tree().process_frame
	var miniboss: Node3D = game.get_node("EnemySpawner").get_miniboss()
	_expect(miniboss.definition.max_health == 1100.0, "the valley has its own mini-boss strength")
	_expect(game.get_node("EnemySpawner").get_boss() == null, "the valley has no final boss")
	get_tree().call_group(MaterialPouch.GROUP, "gather", &"wood", 7)
	if survives:
		RunManager.elapsed = VALLEY.expedition_seconds
		await get_tree().process_frame
	else:
		RunManager.end_run(false)
	_expect(not RunManager.run_active and RunManager.victory == survives, "the expedition ends")
	_expect(not game.get_node(RESULT + "EndlessButton").visible, "no endless expedition")
	var label := game.get_node(RESULT + "StatsBox/MaterialsLabel") as Label
	_expect(label.visible and label.text == "Gesammelt: 7 Holz", "the result lists: " + label.text)
	get_tree().paused = false
	game.free()
	SaveManager.load_game()
	_expect(SaveManager.get_material(&"wood") == 7, "material is saved, survived: %s" % survives)
	_expect(SaveManager.get_boss_victories() == 0, "an expedition is no boss victory")
	_expect(not SaveManager.get_best_run()["victory"], "an expedition is no best run")
	_expect(
		SaveManager.get_beaten_difficulties(VALLEY.id) == int(survives), "surviving opens hard"
	)


func _check_boss_maps_hide_the_counter() -> void:
	RunManager.map = FOREST
	var hud := (load("res://scenes/ui/hud.tscn") as PackedScene).instantiate()
	add_child(hud)
	_expect(not hud.get_node("MaterialCounter").visible, "other maps do not show the counter")
	hud.free()


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _finish() -> void:
	RunManager.abort_run()
	SaveManager.save_path = SaveManager.DEFAULT_SAVE_PATH
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	if _failures.is_empty():
		print("TEST_EXPEDITION OK")
	else:
		push_error("TEST_EXPEDITION FAILED: " + ", ".join(_failures))
