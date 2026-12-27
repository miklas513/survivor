extends Node3D
## Headless test for Orbit Blades: a rotating blade hits a dummy target and scales with level.

var _weapon: Node = null
var _target: Node = null


func _ready() -> void:
	RunManager.start_run()

	var player := Node3D.new()
	player.name = "DummyPlayer"
	player.set_script(load("res://tests/helpers/dummy_player.gd"))
	add_child(player)

	_weapon = load("res://scenes/weapons/orbit_blades.tscn").instantiate()
	player.add_child(_weapon)
	_weapon.position = Vector3(0, 1.2, 0)
	_weapon.set("base_orbit_speed", 0.5)
	_weapon.call("unlock")

	_target = _make_target("DummyTarget", Vector3(0, 0, 2.2))

	for i in 240:
		await get_tree().physics_frame

	var hits := int(_target.get("hits"))
	_weapon.call("upgrade_weapon")
	_weapon.call("upgrade_weapon")
	var level := int(_weapon.call("get_weapon_level"))
	var blades := int(_weapon.call("get_blade_count"))
	print(
		"TEST_ORBIT_BLADES hits=", hits,
		" level=", level,
		" blades=", blades
	)

	if hits >= 2 and level == 3 and blades == 3:
		print("TEST_ORBIT_BLADES OK")
	else:
		push_error("TEST_ORBIT_BLADES FAILED: blade did not hit or level scaling is wrong")


func _make_target(target_name: String, position: Vector3) -> Node:
	var target := StaticBody3D.new()
	target.name = target_name
	target.collision_layer = 4
	target.collision_mask = 0
	target.set_script(load("res://tests/helpers/dummy_target.gd"))
	target.set("health", 100000.0)

	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.4
	capsule.height = 1.5
	shape.shape = capsule
	shape.position = Vector3(0, 0.75, 0)
	target.add_child(shape)

	add_child(target)
	target.global_position = position
	return target
