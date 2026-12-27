extends Node3D

const PLAYER_SCENE := preload("res://scenes/player/player.tscn")
const PINE_SCENE := preload("res://scenes/game/pine.tscn")
const ROCK_PILLAR_SCENE := preload("res://scenes/game/rock_pillar.tscn")
const SPAWNER_SCENE := preload("res://scenes/enemies/enemy_spawner.tscn")
const StragglerReturn := preload("res://scripts/managers/straggler_return.gd")
const OBSTACLE_PATHS: Array[String] = [
	"res://scenes/game/pine.tscn",
	"res://scenes/game/oak.tscn",
	"res://scenes/game/dead_tree.tscn",
	"res://scenes/game/boulder.tscn",
	"res://scenes/game/crystal_cluster.tscn",
	"res://scenes/game/mine_cart.tscn",
	"res://scenes/game/ice_spire.tscn",
	"res://scenes/game/snow_pine.tscn",
	"res://scenes/game/lava_pool.tscn",
	"res://scenes/game/charred_tree.tscn",
]
const WALKER_PATHS: Array[String] = [
	"res://scenes/enemies/skeleton.tscn",
	"res://scenes/enemies/goblin.tscn",
	"res://scenes/enemies/zombie.tscn",
	"res://scenes/enemies/skeleton_champion.tscn",
	"res://scenes/enemies/skeleton_warlord.tscn",
	"res://scenes/bosses/forest_king.tscn",
]
const CAVE_WALKER_PATHS: Array[String] = [
	"res://scenes/enemies/crystal_spider.tscn",
	"res://scenes/enemies/stone_golem.tscn",
	"res://scenes/enemies/mine_warden.tscn",
	"res://scenes/bosses/crystal_queen.tscn",
	"res://scenes/enemies/frost_wolf.tscn",
	"res://scenes/enemies/yeti_chief.tscn",
	"res://scenes/bosses/frost_dragon.tscn",
	"res://scenes/bosses/hell_lord.tscn",
]
const PLAYER_START := Vector3(100.0, 0.0, 0.0)
const OBSTACLE_AHEAD := Vector3(0.0, 0.0, -2.5)
const RUN_FRAMES := 40
const LANE_WIDTH := 20.0
const TREE_DISTANCE := 14.0
const WALKER_DISTANCE := 17.0
const PASSED_TREE_DISTANCE := 13.0
const CHASE_FRAMES := 200
const PLACEMENT_SAMPLES := 200
const RING_TREES := 12
const RING_RADIUS := 27.0

var _failures: Array[String] = []


func _ready() -> void:
	await _check_player_is_blocked()
	await _check_walkers_get_around_trees()
	await _check_placement_avoids_trees()
	if _failures.is_empty():
		print("TEST_OBSTACLES OK")
	else:
		push_error("TEST_OBSTACLES FAILED: " + ", ".join(_failures))


func _check_player_is_blocked() -> void:
	var stage := _create_stage()
	var players: Array[CharacterBody3D] = []
	for i in OBSTACLE_PATHS.size():
		var start := PLAYER_START + Vector3.RIGHT * LANE_WIDTH * i
		_place(load(OBSTACLE_PATHS[i]), stage, start + OBSTACLE_AHEAD)
		var player := _place(PLAYER_SCENE, stage, start) as CharacterBody3D
		player.set("joystick_input", Vector2.UP)
		players.append(player)
	await _wait(RUN_FRAMES)

	for i in players.size():
		var obstacle_z := PLAYER_START.z + OBSTACLE_AHEAD.z
		var stopped := players[i].global_position.z > obstacle_z
		_expect(stopped, "%s blocks the player" % OBSTACLE_PATHS[i].get_file())
	stage.free()


func _check_walkers_get_around_trees() -> void:
	var stage := _create_stage()
	var player := _create_dummy_player(stage)
	var walkers: Array[Node3D] = []
	var paths := WALKER_PATHS + CAVE_WALKER_PATHS
	for i in paths.size():
		var direction := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / paths.size())
		var obstacle := ROCK_PILLAR_SCENE if paths[i] in CAVE_WALKER_PATHS else PINE_SCENE
		_place(obstacle, stage, direction * TREE_DISTANCE)
		var walker := _place(load(paths[i]), stage, direction * WALKER_DISTANCE)
		walker.set("auto_attack", false)
		walkers.append(walker)

	var closest: Array[float] = []
	closest.resize(walkers.size())
	closest.fill(INF)
	for frame in CHASE_FRAMES:
		await get_tree().physics_frame
		for i in walkers.size():
			var distance := walkers[i].global_position.distance_to(player.global_position)
			closest[i] = minf(closest[i], distance)
	for i in walkers.size():
		var passed := closest[i] < PASSED_TREE_DISTANCE
		_expect(passed, "%s gets around an obstacle, %.1f m left" % [walkers[i].name, closest[i]])
	stage.free()


func _check_placement_avoids_trees() -> void:
	var stage := _create_stage()
	var player := _create_dummy_player(stage)
	for i in RING_TREES:
		var direction := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / RING_TREES)
		_place(PINE_SCENE, stage, direction * RING_RADIUS)
	var stragglers := StragglerReturn.new()
	stragglers.player = player
	stage.add_child(stragglers)
	var spawner := _place(SPAWNER_SCENE, stage, Vector3.ZERO)
	await _wait(2)

	var world := get_world_3d()
	for i in PLACEMENT_SAMPLES:
		var returned: Vector3 = stragglers.call("_pick_hidden_position", 0.0)
		_expect(Obstacles.is_free(world, returned), "returned enemy is not in a tree")
	var blocked := Vector3.FORWARD * RING_RADIUS
	_expect(not Obstacles.is_free(world, blocked), "a tree is not free ground")
	var skeleton: PackedScene = load(WALKER_PATHS[0])
	var spawned: Node3D = spawner.call("_spawn_near_player", skeleton, blocked)
	_expect(Obstacles.is_free(world, spawned.global_position), "spawned enemy is not in a tree")
	stage.free()


func _create_stage() -> Node3D:
	var stage := Node3D.new()
	add_child(stage)
	return stage


func _create_dummy_player(stage: Node3D) -> Node3D:
	var player := Node3D.new()
	player.set_script(load("res://tests/helpers/dummy_player.gd"))
	stage.add_child(player)
	return player


func _place(scene: PackedScene, stage: Node3D, target: Vector3) -> Node3D:
	var node := scene.instantiate() as Node3D
	node.position = target
	stage.add_child(node)
	return node


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


func _expect(condition: bool, description: String) -> void:
	if not condition and description not in _failures:
		_failures.append(description)
