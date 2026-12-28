extends Node

const TEST_SAVE := "user://test_spawn_place.cfg"
const GAME_SCENE := preload("res://scenes/game/game.tscn")
const ENEMY_COUNT := 14
const ENEMY_DISTANCE := 12.0
const WATCHED_FRAMES := 30
const MAX_DRIFT := 0.1


func _ready() -> void:
	SaveManager.save_path = TEST_SAVE
	SaveManager.reset_progress()
	var game := GAME_SCENE.instantiate()
	add_child(game)
	var spawner := game.get_node("EnemySpawner")
	spawner.set_physics_process(false)
	await get_tree().physics_frame
	var hero := get_tree().get_first_node_in_group("player") as Node3D
	var start := hero.global_position
	for index in ENEMY_COUNT:
		var offset := Vector3.RIGHT.rotated(Vector3.UP, TAU * index / ENEMY_COUNT)
		spawner.call("_spawn_enemy", offset * ENEMY_DISTANCE)
	for frame in WATCHED_FRAMES:
		await get_tree().physics_frame
	var drift := hero.global_position.distance_to(start)
	RunManager.abort_run()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	if drift <= MAX_DRIFT:
		print("TEST_SPAWN_PLACE OK")
	else:
		push_error("TEST_SPAWN_PLACE FAILED: spawning enemies carried the hero %.1f m" % drift)
	get_tree().quit(0 if drift <= MAX_DRIFT else 1)
