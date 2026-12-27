extends Node3D
## Headless functional test for the enemy spawner and skeleton scene.

var _spawner: Node = null


func _ready() -> void:
	_build_world()
	await get_tree().process_frame

	RunManager.start_run()

	_spawner = load("res://scenes/enemies/enemy_spawner.tscn").instantiate()
	add_child(_spawner)

	for i in 150:
		await get_tree().physics_frame

	var count := get_tree().get_nodes_in_group("enemies").size()
	print("TEST_ENEMIES alive=", count)
	if count > 0:
		print("TEST_ENEMIES OK")
	else:
		push_error("TEST_ENEMIES FAILED: no enemy spawned")


func _build_world() -> void:
	var ground := StaticBody3D.new()
	ground.collision_layer = 1
	ground.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(60, 1, 60)
	shape.shape = box
	shape.position = Vector3(0, -0.5, 0)
	ground.add_child(shape)
	add_child(ground)

	var player := Node3D.new()
	player.name = "DummyPlayer"
	player.set_script(load("res://tests/helpers/dummy_player.gd"))
	add_child(player)
