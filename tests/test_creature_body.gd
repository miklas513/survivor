extends Node3D

const ENEMY_DIRECTORY := "res://data/enemies"
const SKELETON_SCENE := "res://scenes/enemies/skeleton.tscn"
const FLASH_FRAMES := 12
const WALK_FRAMES := 10

var _failures: Array[String] = []


func _ready() -> void:
	RunManager.start_run()
	var player := Node3D.new()
	player.set_script(load("res://tests/helpers/dummy_player.gd"))
	add_child(player)
	player.global_position = Vector3(0.0, 0.0, 20.0)

	for definition in ResourceDirectory.load_of_type(ENEMY_DIRECTORY, EnemyDefinition):
		await _check_hit_flash(definition.scene_path)
	await _check_walk_animation()
	_check_skeleton_model()

	if _failures.is_empty():
		print("TEST_CREATURE_BODY OK")
	else:
		push_error("TEST_CREATURE_BODY FAILED: " + ", ".join(_failures))


func _check_hit_flash(scene_path: String) -> void:
	var enemy := _spawn(scene_path)
	var body := enemy.get_node("Body") as CreatureBody
	_expect(body != null, "%s has a CreatureBody" % scene_path)
	if body == null:
		enemy.queue_free()
		return
	_expect(not body.is_flashing(), "%s starts without a flash" % scene_path)
	enemy.call("take_damage", 1.0)
	_expect(body.is_flashing(), "%s flashes when hit" % scene_path)
	for i in FLASH_FRAMES:
		await get_tree().physics_frame
	_expect(not body.is_flashing(), "%s stops flashing" % scene_path)
	enemy.queue_free()


func _check_walk_animation() -> void:
	var enemy := _spawn(SKELETON_SCENE)
	var body := enemy.get_node("Body") as CreatureBody
	var phase_before := body.walk_phase
	for i in WALK_FRAMES:
		await get_tree().physics_frame
	_expect(body.walk_phase != phase_before, "walking advances the animation")
	enemy.queue_free()


func _check_skeleton_model() -> void:
	var enemy := _spawn(SKELETON_SCENE)
	var body := enemy.get_node("Body") as MeshInstance3D
	_expect(body.mesh is ArrayMesh, "skeleton uses a built model")
	_expect(body.mesh.get_surface_count() == 1, "skeleton is drawn in one call")
	var bounds := body.transform * body.get_aabb()
	_expect(absf(bounds.position.y) < 0.05, "skeleton stands on the ground")
	var bar := enemy.get_node("HealthBar") as Node3D
	_expect(bounds.end.y < bar.position.y, "health bar floats above the skeleton")
	var shape := (enemy.get_node("CollisionShape3D") as CollisionShape3D).shape as CapsuleShape3D
	_expect(is_equal_approx(shape.radius, 0.4), "collision radius is unchanged")
	_expect(is_equal_approx(shape.height, 1.5), "collision height is unchanged")
	enemy.queue_free()


func _spawn(scene_path: String) -> Node3D:
	var enemy := (load(scene_path) as PackedScene).instantiate() as Node3D
	add_child(enemy)
	return enemy


func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures.append(description)
