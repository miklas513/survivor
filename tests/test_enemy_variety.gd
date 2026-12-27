extends Node3D

var _player: Node3D = null
var _failures: int = 0


func _ready() -> void:
	_build_world()
	await get_tree().process_frame

	RunManager.start_run()
	seed(12345)

	var spawner = load("res://scenes/enemies/enemy_spawner.tscn").instantiate()
	add_child(spawner)
	await get_tree().process_frame
	spawner.set_physics_process(false)

	var definitions: Array = spawner.get_definitions()
	print("TEST_ENEMY_VARIETY definitions=", definitions.size())
	_check(definitions.size() == 6, "expected 6 enemy definitions")

	_check_ids(spawner, 0.0, [&"skeleton"])
	_check_ids(spawner, 130.0, [&"skeleton", &"goblin"])
	_check_ids(spawner, 250.0, [&"skeleton", &"goblin", &"zombie", &"skeleton_champion"])
	_check_ids(
		spawner, 370.0, [&"skeleton", &"goblin", &"zombie", &"skeleton_champion", &"shadow_bat"]
	)

	var seen := {}
	for i in 400:
		var picked: EnemyDefinition = spawner.pick_definition_for_time(370.0)
		if picked != null:
			seen[picked.id] = true
	_check(seen.size() >= 4, "weighted spawn table should offer variety")

	for definition in definitions:
		await _verify_definition(definition)

	if _failures == 0:
		print("TEST_ENEMY_VARIETY OK types=", definitions.size())
	else:
		push_error("TEST_ENEMY_VARIETY FAILED: %d issue(s)" % _failures)


func _build_world() -> void:
	_player = Node3D.new()
	_player.name = "DummyPlayer"
	_player.set_script(load("res://tests/helpers/dummy_player.gd"))
	add_child(_player)


func _check_ids(spawner: Node, seconds: float, expected: Array) -> void:
	var available: Array = spawner.get_available_definitions(seconds)
	var ids: Array = []
	for definition in available:
		ids.append(definition.id)
	_check(
		available.size() == expected.size(), "unexpected pool size at %.0fs: %s" % [seconds, ids]
	)
	for expected_id in expected:
		_check(ids.has(expected_id), "missing %s at %.0fs" % [expected_id, seconds])


func _verify_definition(definition: EnemyDefinition) -> void:
	var scene := load(definition.scene_path) as PackedScene
	if scene == null:
		_fail("%s has no loadable scene" % definition.id)
		return

	var enemy := scene.instantiate() as Node3D
	add_child(enemy)
	enemy.global_position = _player.global_position + Vector3(12.0, 0.0, 0.0)
	enemy.set("rare_drop_chance", 0.0)
	enemy.call("setup", 1.0)
	await get_tree().physics_frame

	_check(
		absf(float(enemy.get("max_health")) - definition.max_health) < 0.01,
		"%s max_health" % definition.id
	)
	_check(
		absf(float(enemy.get("health")) - definition.max_health) < 0.01, "%s health" % definition.id
	)
	_check(
		absf(float(enemy.get("move_speed")) - definition.move_speed) < 0.01,
		"%s move_speed" % definition.id
	)
	_check(
		absf(float(enemy.get("contact_damage")) - definition.contact_damage) < 0.01,
		"%s contact_damage" % definition.id
	)
	_check(int(enemy.get("xp_value")) == definition.xp_value, "%s xp_value" % definition.id)

	var collides_with_world := definition.behavior != EnemyDefinition.BEHAVIOR_FLYER
	_check(
		enemy.get_collision_mask_value(1) == collides_with_world,
		"%s world collision" % definition.id
	)

	var start_distance := enemy.global_position.distance_to(_player.global_position)
	for i in 30:
		await get_tree().physics_frame
	var end_distance := enemy.global_position.distance_to(_player.global_position)
	_check(end_distance < start_distance - 0.05, "%s should chase the player" % definition.id)

	var death_position := enemy.global_position
	enemy.call("take_damage", 100000.0)
	await get_tree().physics_frame
	await get_tree().physics_frame

	var crystal: Node3D = null
	for drop in get_tree().get_nodes_in_group("pickups"):
		var drop_3d := drop as Node3D
		if drop_3d != null and drop_3d.global_position.distance_to(death_position) < 1.5:
			crystal = drop_3d
			break

	_check(crystal != null, "%s should drop an XP crystal" % definition.id)
	if crystal != null:
		_check(int(crystal.get("value")) == definition.xp_value, "%s crystal value" % definition.id)
		crystal.queue_free()
		await get_tree().physics_frame


func _check(condition: bool, message: String) -> void:
	if not condition:
		_fail(message)


func _fail(message: String) -> void:
	_failures += 1
	push_error("TEST_ENEMY_VARIETY: " + message)
