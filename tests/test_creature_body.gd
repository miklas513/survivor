extends Node3D

const ENEMY_DIRECTORIES: Array[String] = [
	"res://data/enemies",
	"res://data/enemies/mine",
	"res://data/enemies/ice",
	"res://data/enemies/inferno",
]
const BOSS_SCENES: Array[String] = [
	"res://scenes/bosses/forest_king.tscn",
	"res://scenes/bosses/crystal_queen.tscn",
	"res://scenes/bosses/frost_dragon.tscn",
	"res://scenes/bosses/hell_lord.tscn",
]
const SKELETON_SCENE := "res://scenes/enemies/skeleton.tscn"
const FOREST_KING_SCENE := "res://scenes/bosses/forest_king.tscn"
const PLAYER_SCENE := "res://scenes/player/player.tscn"
const GROUND_TOLERANCE := 0.05
const SKELETON_COLLISION := Vector2(0.4, 1.5)
const FOREST_KING_COLLISION := Vector2(0.9, 2.8)
const PLAYER_COLLISION := Vector2(0.4, 1.7)
const SETTLE_SECONDS := 1.0
const FLASH_FRAMES := 12
const WALK_FRAMES := 10

var _failures: Array[String] = []


func _ready() -> void:
	RunManager.start_run()
	var player := Node3D.new()
	player.set_script(load("res://tests/helpers/dummy_player.gd"))
	add_child(player)
	player.global_position = Vector3(0.0, 0.0, 20.0)

	var scene_paths: Array[String] = BOSS_SCENES.duplicate()
	for directory in ENEMY_DIRECTORIES:
		for definition in ResourceDirectory.load_of_type(directory, EnemyDefinition):
			scene_paths.append(definition.scene_path)
	for scene_path in scene_paths:
		_check_model(scene_path)
	await _check_hit_flashes(scene_paths)
	await _check_walk_animation(SKELETON_SCENE)
	await _check_walk_animation(FOREST_KING_SCENE)
	_check_health_bars(scene_paths)
	_check_collision(SKELETON_SCENE, SKELETON_COLLISION)
	_check_collision(FOREST_KING_SCENE, FOREST_KING_COLLISION)
	_check_collision(PLAYER_SCENE, PLAYER_COLLISION)
	_check_model(PLAYER_SCENE)
	_check_standing_still()

	if _failures.is_empty():
		print("TEST_CREATURE_BODY OK")
	else:
		push_error("TEST_CREATURE_BODY FAILED: " + ", ".join(_failures))


func _check_hit_flashes(scene_paths: Array[String]) -> void:
	var enemies: Array[Node3D] = []
	for scene_path in scene_paths:
		var enemy := _spawn(scene_path)
		enemies.append(enemy)
		var body := enemy.get_node("Body") as CreatureBody
		_expect(not body.is_flashing(), "%s starts without a flash" % scene_path)
		enemy.call("take_damage", 1.0)
		_expect(body.is_flashing(), "%s flashes when hit" % scene_path)
	for i in FLASH_FRAMES:
		await get_tree().physics_frame
	for enemy in enemies:
		var body := enemy.get_node("Body") as CreatureBody
		_expect(not body.is_flashing(), "%s stops flashing" % enemy.name)
		enemy.queue_free()


func _check_walk_animation(scene_path: String) -> void:
	var enemy := _spawn(scene_path)
	var body := enemy.get_node("Body") as CreatureBody
	var phase_before := body.walk_phase
	for i in WALK_FRAMES:
		await get_tree().physics_frame
	_expect(body.walk_phase != phase_before, "%s moves its limbs while walking" % scene_path)
	enemy.queue_free()


func _check_standing_still() -> void:
	var body := CreatureBody.new()
	add_child(body)
	body.walk_phase = 1.0
	body.stand_still(SETTLE_SECONDS)
	_expect(is_zero_approx(sin(body.walk_phase)), "limbs return to rest when standing still")
	body.queue_free()


func _check_model(scene_path: String) -> void:
	var enemy := _spawn(scene_path)
	var body := enemy.get_node("Body") as MeshInstance3D
	_expect(body.mesh is ArrayMesh, "%s uses a built model" % scene_path)
	_expect(body.mesh.get_surface_count() == 1, "%s is drawn in one call" % scene_path)
	var bottom := (body.transform * body.get_aabb()).position.y
	_expect(bottom > -GROUND_TOLERANCE, "%s stays above the ground" % scene_path)
	enemy.queue_free()


func _check_health_bars(scene_paths: Array[String]) -> void:
	for scene_path in scene_paths:
		var enemy := _spawn(scene_path)
		var bar := enemy.get_node_or_null("HealthBar") as Node3D
		var body := enemy.get_node("Body") as MeshInstance3D
		if bar != null:
			var top := (body.transform * body.get_aabb()).end.y
			_expect(top < bar.position.y, "%s is lower than its health bar" % scene_path)
		enemy.queue_free()


func _check_collision(scene_path: String, radius_and_height: Vector2) -> void:
	var enemy := _spawn(scene_path)
	var shape := (enemy.get_node("CollisionShape3D") as CollisionShape3D).shape as CapsuleShape3D
	var actual := Vector2(shape.radius, shape.height)
	_expect(actual.is_equal_approx(radius_and_height), "%s keeps its collision" % scene_path)
	enemy.queue_free()


func _spawn(scene_path: String) -> Node3D:
	var enemy := (load(scene_path) as PackedScene).instantiate() as Node3D
	add_child(enemy)
	return enemy


func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures.append(description)
