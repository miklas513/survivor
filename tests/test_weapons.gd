extends Node3D
## Headless functional test for the auto-attack weapon pivot and magic bolt.

var _target: Node = null
var _pivot: Node = null


func _ready() -> void:
	RunManager.start_run()

	var player := Node3D.new()
	player.name = "DummyPlayer"
	player.set_script(load("res://tests/helpers/dummy_player.gd"))
	add_child(player)

	_pivot = load("res://scenes/weapons/weapon_pivot.tscn").instantiate()
	player.add_child(_pivot)

	_target = StaticBody3D.new()
	_target.name = "DummyEnemy"
	_target.collision_layer = 4
	_target.collision_mask = 0
	_target.set_script(load("res://tests/helpers/dummy_target.gd"))
	_target.set("health", 100000.0)
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.4
	capsule.height = 1.5
	shape.shape = capsule
	shape.position = Vector3(0, 0.75, 0)
	_target.add_child(shape)
	add_child(_target)
	_target.global_position = Vector3(0, 0, -6)

	for i in 40:
		await get_tree().physics_frame

	print("TEST_WEAPONS level_before=", _pivot.call("get_weapon_level"))
	_pivot.call("upgrade_weapon")
	_pivot.call("upgrade_weapon")
	print("TEST_WEAPONS level_after=", _pivot.call("get_weapon_level"))

	for i in 180:
		await get_tree().physics_frame

	var hits: int = int(_target.get("hits"))
	print("TEST_WEAPONS hits=", hits)
	if hits > 0:
		print("TEST_WEAPONS OK")
	else:
		push_error("TEST_WEAPONS FAILED: no bolt hit the target")
