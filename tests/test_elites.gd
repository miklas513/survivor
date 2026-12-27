extends Node3D
## Headless test for elite definitions, damage reduction and richer XP drops.

var _player: Node3D = null
var _failures: int = 0


func _ready() -> void:
	_build_world()
	await get_tree().process_frame

	RunManager.start_run()
	seed(4242)

	var spawner = load("res://scenes/enemies/enemy_spawner.tscn").instantiate()
	add_child(spawner)
	await get_tree().process_frame
	spawner.set_physics_process(false)

	var definitions: Array = spawner.get_definitions()
	print("TEST_ELITES definitions=", definitions.size())
	_check(definitions.size() == 6, "expected 6 enemy definitions including the elite")

	var champion: EnemyDefinition = null
	for definition in definitions:
		if definition.id == &"skeleton_champion":
			champion = definition
			break

	_check(champion != null, "missing skeleton_champion definition")
	if champion == null:
		_finish()
		return

	_check(champion.is_elite, "skeleton_champion must be flagged as elite")
	_check(absf(champion.unlock_time - 240.0) < 0.01, "elite should unlock at 04:00")
	_check(absf(champion.damage_reduction - 0.3) < 0.01, "elite should be armored")
	_check(champion.xp_value > 1, "elite should be worth more XP")

	_check(not _pool_ids(spawner, 239.9).has(&"skeleton_champion"), "elite must not spawn before 04:00")
	_check(_pool_ids(spawner, 240.0).has(&"skeleton_champion"), "elite must be available from 04:00")

	var champion_picks := 0
	for i in 500:
		var picked: EnemyDefinition = spawner.pick_definition_for_time(240.0)
		if picked != null and picked.id == &"skeleton_champion":
			champion_picks += 1
	_check(champion_picks > 0, "weighted spawn table should include the elite")

	await _verify_champion(champion)
	_finish()


func _build_world() -> void:
	_player = Node3D.new()
	_player.name = "DummyPlayer"
	_player.set_script(load("res://tests/helpers/dummy_player.gd"))
	add_child(_player)


func _pool_ids(spawner: Node, seconds: float) -> Array:
	var ids: Array = []
	for definition in spawner.get_available_definitions(seconds):
		ids.append(definition.id)
	return ids


func _verify_champion(definition: EnemyDefinition) -> void:
	var scene := load(definition.scene_path) as PackedScene
	if scene == null:
		_fail("elite has no loadable scene")
		return

	var enemy := scene.instantiate() as Node3D
	add_child(enemy)
	enemy.global_position = _player.global_position + Vector3(10.0, 0.0, 0.0)
	enemy.set("rare_drop_chance", 0.0)
	enemy.call("setup", 1.0)
	await get_tree().physics_frame

	_check(absf(float(enemy.get("max_health")) - 240.0) < 0.01, "elite max_health")
	_check(absf(float(enemy.get("health")) - 240.0) < 0.01, "elite health")
	_check(absf(float(enemy.get("move_speed")) - definition.move_speed) < 0.01, "elite move_speed")
	_check(absf(float(enemy.get("contact_damage")) - definition.contact_damage) < 0.01, "elite contact_damage")
	_check(int(enemy.get("xp_value")) == definition.xp_value, "elite xp_value")
	_check(absf(float(enemy.get("damage_reduction")) - 0.3) < 0.01, "elite damage_reduction")
	_check(enemy.get_node_or_null("Aura") != null, "elite should have an aura visual")

	enemy.call("take_damage", 100.0)
	await get_tree().physics_frame
	_check(absf(float(enemy.get("health")) - 170.0) < 0.01, "armor should reduce incoming damage by 30%")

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

	_check(crystal != null, "elite should drop an XP crystal")
	if crystal != null:
		_check(int(crystal.get("value")) == 6, "elite crystal should be worth 6 XP")
		crystal.queue_free()
		await get_tree().physics_frame


func _finish() -> void:
	if _failures == 0:
		print("TEST_ELITES OK elite_xp=6")
	else:
		push_error("TEST_ELITES FAILED: %d issue(s)" % _failures)


func _check(condition: bool, message: String) -> void:
	if not condition:
		_fail(message)


func _fail(message: String) -> void:
	_failures += 1
	push_error("TEST_ELITES: " + message)
