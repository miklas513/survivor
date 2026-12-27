extends Node3D

const TEST_SAVE_PATH := "user://test_straggler_return_save.cfg"
const SETTLE_FRAMES := 3
const SKELETON_PATH := "res://scenes/enemies/skeleton.tscn"
const LEFT_BEHIND_PATHS: Array[String] = [
	SKELETON_PATH,
	"res://scenes/enemies/shadow_bat.tscn",
	"res://scenes/enemies/skeleton_warlord.tscn",
	"res://scenes/bosses/forest_king.tscn",
]
const COPIES_PER_SCENE := 5
const PLAYER_POSITION := Vector3(300.0, 0.0, -200.0)
const LEFT_BEHIND_OFFSET := Vector3(-60.0, 0.0, 0.0)
const RUN_DIRECTIONS: Array[Vector3] = [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]
const RUN_SPEED := 6.0
const PLACEMENT_SAMPLES := 100
const MIN_AHEAD_SHARE := 0.7
const NEARBY_OFFSET := Vector3(0.0, 0.0, 26.0)
const COPY_SPACING := 4.0
const MAX_RETURN_DISTANCE := 31.0
const MAX_WALKED_DISTANCE := 1.0
const WOUNDED_HEALTH := 7.0

var _failures: int = 0
var _game: Node3D = null
var _spawner: Node = null


func _ready() -> void:
	_delete_test_save()
	SaveManager.save_path = TEST_SAVE_PATH
	SaveManager.reset_progress()
	_start_game_without_spawns()

	await _check_left_behind_enemies_return()
	await _check_nearby_enemy_stays()
	_check_runner_is_cut_off()

	_cleanup()
	if _failures == 0:
		print("TEST_STRAGGLER_RETURN OK scenes=", LEFT_BEHIND_PATHS.size())


func _start_game_without_spawns() -> void:
	_game = load("res://scenes/game/game.tscn").instantiate()
	add_child(_game)
	_spawner = _game.get_node("EnemySpawner")
	_spawner.set_physics_process(false)
	_game.get_node("Player").global_position = PLAYER_POSITION
	_game.get_node("CameraRig").global_position = PLAYER_POSITION


func _check_left_behind_enemies_return() -> void:
	var enemies: Array[Node3D] = []
	for path in LEFT_BEHIND_PATHS:
		for i in COPIES_PER_SCENE:
			var spread := Vector3(0.0, 0.0, COPY_SPACING * enemies.size())
			enemies.append(_spawn(path, LEFT_BEHIND_OFFSET + spread))
	await _settle()

	var camera := get_viewport().get_camera_3d()
	for enemy in enemies:
		var distance := enemy.global_position.distance_to(PLAYER_POSITION)
		_check(
			distance <= MAX_RETURN_DISTANCE, "%s returns, is %.1f m away" % [enemy.name, distance]
		)
		_check(
			not camera.is_position_in_frustum(enemy.global_position),
			"%s returns outside the view" % enemy.name
		)
		_check(is_equal_approx(enemy.get("health"), WOUNDED_HEALTH), "%s keeps health" % enemy.name)
		enemy.queue_free()


func _check_nearby_enemy_stays() -> void:
	var enemy := _spawn(SKELETON_PATH, NEARBY_OFFSET)
	var start := enemy.global_position
	await _settle()
	_check(enemy.global_position.distance_to(start) <= MAX_WALKED_DISTANCE, "nearby enemy stays")


func _check_runner_is_cut_off() -> void:
	var stragglers := _game.get_node("StragglerReturn")
	var player := _game.get_node("Player") as CharacterBody3D
	for direction in RUN_DIRECTIONS:
		player.velocity = direction * RUN_SPEED
		var ahead := 0
		for i in PLACEMENT_SAMPLES:
			var spot: Vector3 = stragglers.call("_pick_hidden_position", 0.0)
			if (spot - player.global_position).dot(direction) > 0.0:
				ahead += 1
		var share := float(ahead) / PLACEMENT_SAMPLES
		_check(
			share >= MIN_AHEAD_SHARE, "enemies cut off a runner to %s, %.2f" % [direction, share]
		)


func _spawn(path: String, offset: Vector3) -> Node3D:
	var enemy := load(path).instantiate() as Node3D
	_spawner.add_child(enemy)
	enemy.global_position = PLAYER_POSITION + offset
	enemy.set("health", WOUNDED_HEALTH)
	return enemy


func _settle() -> void:
	for i in SETTLE_FRAMES:
		await get_tree().physics_frame


func _check(condition: bool, label: String) -> void:
	if condition:
		return
	_failures += 1
	push_error("TEST_STRAGGLER_RETURN FAILED: " + label)


func _cleanup() -> void:
	_game.queue_free()
	RunManager.abort_run()
	SaveManager.save_path = SaveManager.DEFAULT_SAVE_PATH
	SaveManager.load_game()
	_delete_test_save()


func _delete_test_save() -> void:
	if FileAccess.file_exists(TEST_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH))
