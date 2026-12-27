extends Node3D
## Headless test for the Fireball weapon: explosion hits multiple targets and applies burn.

var _weapon: Node = null
var _target_a: Node = null
var _target_b: Node = null


func _ready() -> void:
	RunManager.start_run()

	var player := Node3D.new()
	player.name = "DummyPlayer"
	player.set_script(load("res://tests/helpers/dummy_player.gd"))
	add_child(player)

	_weapon = load("res://scenes/weapons/fireball_weapon.tscn").instantiate()
	player.add_child(_weapon)
	_weapon.call("unlock")

	_target_a = _make_target("DummyA", Vector3(-0.8, 0, -7))
	_target_b = _make_target("DummyB", Vector3(0.8, 0, -7))

	for i in 240:
		await get_tree().physics_frame

	var hits_a := int(_target_a.get("hits"))
	var hits_b := int(_target_b.get("hits"))
	var burns_a := int(_target_a.get("burn_count"))
	var burns_b := int(_target_b.get("burn_count"))
	print(
		"TEST_FIREBALL hits_a=", hits_a,
		" hits_b=", hits_b,
		" burns_a=", burns_a,
		" burns_b=", burns_b,
		" level=", _weapon.call("get_weapon_level")
	)

	if hits_a > 0 and hits_b > 0 and burns_a > 0 and burns_b > 0:
		print("TEST_FIREBALL OK")
	else:
		push_error("TEST_FIREBALL FAILED: explosion did not hit/burn both targets")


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
