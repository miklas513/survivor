extends Node3D

const ORB_SCENE_PATH := "res://scenes/enemies/health_orb.tscn"
const SKELETON_SCENE := preload("res://scenes/enemies/skeleton.tscn")
const DummyPlayer := preload("res://tests/helpers/dummy_player.gd")
const ENEMY_DIRECTORIES: Array[String] = [
	"res://data/enemies",
	"res://data/enemies/mine",
	"res://data/enemies/ice",
	"res://data/enemies/inferno",
]
const ORB_GROUP := &"health_orbs"
const NORMAL_CHANCE := 0.01
const ELITE_CHANCE := 0.03
const ORB_OFFSET := Vector3(2.0, 0.5, 0.0)
const FAR_AWAY := Vector3(80.0, 0.0, 0.0)
const PICKUP_FRAMES := 60

var _failures: Array[String] = []
var _player: Node3D = null


func _ready() -> void:
	_player = Node3D.new()
	_player.set_script(DummyPlayer)
	add_child(_player)

	_check_chances()
	_check_enemy_drops()
	await _check_healing()
	if _failures.is_empty():
		print("TEST_HEALTH_ORBS OK")
	else:
		push_error("TEST_HEALTH_ORBS FAILED: " + ", ".join(_failures))


func _check_chances() -> void:
	for directory in ENEMY_DIRECTORIES:
		for definition in ResourceDirectory.load_of_type(directory, EnemyDefinition):
			var expected := ELITE_CHANCE if definition.get("is_elite") else NORMAL_CHANCE
			var chance: Variant = definition.get("health_drop_chance")
			_expect(chance == expected, "%s drops with %.3f" % [definition.resource_path, expected])


func _check_enemy_drops() -> void:
	_expect(_orbs_after_kill(1.0) == 1, "a certain drop leaves one orb")
	_expect(_orbs_after_kill(0.0) == 0, "no drop leaves no orb")


func _orbs_after_kill(chance: float) -> int:
	var enemy := SKELETON_SCENE.instantiate()
	enemy.definition = enemy.definition.duplicate()
	enemy.definition.set("health_drop_chance", chance)
	add_child(enemy)
	enemy.global_position = FAR_AWAY
	enemy.take_damage(enemy.max_health)
	var orbs := get_tree().get_nodes_in_group(ORB_GROUP)
	for orb in orbs:
		orb.free()
	return orbs.size()


func _check_healing() -> void:
	var orb := (load(ORB_SCENE_PATH) as PackedScene).instantiate() as Node3D
	add_child(orb)
	orb.global_position = ORB_OFFSET
	await _wait(PICKUP_FRAMES)
	_expect(is_instance_valid(orb), "an orb waits while the player is healthy")

	_player.call("take_damage", 50.0)
	await _wait(PICKUP_FRAMES)
	_expect(not is_instance_valid(orb), "a hurt player collects the orb")
	var health: float = _player.get("health")
	_expect(is_equal_approx(health, 70.0), "an orb heals 20 percent, health is %.1f" % health)


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures.append(description)
