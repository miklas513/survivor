extends Node3D

const TEST_SAVE := "user://test_soldiers.cfg"
const GAME_SCENE := preload("res://scenes/game/game.tscn")
const SKELETON_SCENE := preload("res://scenes/enemies/skeleton.tscn")
const HERO_SCRIPT := preload("res://tests/helpers/dummy_player.gd")
const SWORDSMAN := preload("res://data/troops/swordsman.tres")
const ARCHER := preload("res://data/troops/archer.tres")
const FAR_AWAY := Vector3(0.0, 0.0, -60.0)
const TOUGH := 100000.0
const FIGHT_FRAMES := 60
const STAGE_FRAMES := 120

var _failures: Array[String] = []
var _hero: Node3D = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	SaveManager.save_path = TEST_SAVE
	SaveManager.reset_progress()
	RunManager.start_run()
	_hero = Node3D.new()
	_hero.set_script(HERO_SCRIPT)
	_hero.position = FAR_AWAY
	add_child(_hero)
	_check_swordsman(Vector3(-60.0, 0.0, 0.0))
	_check_archer(Vector3.ZERO)
	_check_far_enemy(SWORDSMAN, Vector3(60.0, 0.0, 0.0))
	_check_far_enemy(ARCHER, Vector3(120.0, 0.0, 0.0))
	_check_turret_site(Vector3(180.0, 0.0, 0.0))
	await _wait(STAGE_FRAMES)
	await _check_attack_on_soldier()
	_hero.free()
	RunManager.abort_run()
	await _check_garrison()
	await _check_other_maps()
	_finish()


func _station(troop: TroopDefinition, level: int, post: Vector3) -> Soldier:
	var soldier := Garrison.create_soldier(troop, level, post)
	add_child(soldier)
	return soldier


func _place_enemy(place: Vector3, health: float) -> Node3D:
	var enemy := SKELETON_SCENE.instantiate() as Node3D
	enemy.position = place
	add_child(enemy)
	enemy.set("max_health", health)
	enemy.set("health", health)
	return enemy


func _wait(frames: int) -> void:
	for frame in frames:
		await get_tree().physics_frame


func _check_swordsman(post: Vector3) -> void:
	var soldier := _station(SWORDSMAN, 1, post)
	_expect(is_equal_approx(soldier.health, SWORDSMAN.get_health(1)), "a soldier starts healthy")
	var enemy := _place_enemy(post + Vector3(0.0, 0.0, 5.0), 1.0)
	var farthest := 0.0
	for frame in STAGE_FRAMES - 5:
		await get_tree().physics_frame
		farthest = maxf(farthest, soldier.global_position.distance_to(post))
	_expect(not is_instance_valid(enemy), "a swordsman defeats a weak enemy")
	_expect(farthest > 0.5, "he goes to meet it")
	_expect(soldier.global_position.distance_to(post) < 0.5, "and returns to his post")
	soldier.free()


func _check_archer(post: Vector3) -> void:
	var soldier := _station(ARCHER, 1, post)
	var enemy := _place_enemy(post + Vector3(0.0, 0.0, ARCHER.guard_distance - 1.0), TOUGH)
	await _wait(FIGHT_FRAMES)
	_expect(enemy.get("health") < TOUGH, "an archer hits from afar")
	_expect(soldier.global_position.is_equal_approx(post), "an archer stays at the post")
	enemy.free()
	soldier.free()


func _check_far_enemy(troop: TroopDefinition, post: Vector3) -> void:
	var soldier := _station(troop, 1, post)
	var enemy := _place_enemy(post + Vector3(0.0, 0.0, troop.guard_distance + 4.0), TOUGH)
	enemy.set("move_speed", 0.0)
	await _wait(FIGHT_FRAMES)
	_expect(soldier.global_position.is_equal_approx(post), "%s ignores far enemies" % troop.id)
	_expect(is_equal_approx(enemy.get("health"), TOUGH), "%s does not reach them" % troop.id)
	enemy.free()
	soldier.free()


func _check_attack_on_soldier() -> void:
	var soldier := _station(SWORDSMAN, 1, Vector3.ZERO)
	var falls: Array[bool] = []
	soldier.fallen.connect(func() -> void: falls.append(true))
	var enemy := _place_enemy(Vector3(0.0, 0.0, 2.0), TOUGH)
	await _wait(FIGHT_FRAMES)
	_expect(soldier.health < soldier.max_health, "enemies attack soldiers")
	_expect(is_zero_approx(_hero.damage_taken), "the far hero has peace")
	soldier.take_damage(TOUGH)
	soldier.take_damage(TOUGH)
	_expect(falls.size() == 1 and not soldier.is_alive(), "a soldier falls once")
	_expect(not soldier.is_in_group(Soldier.SOLDIER_GROUP), "the fallen leave the map")
	var before: float = enemy.get("health")
	var place := soldier.global_position
	await _wait(40)
	_expect(is_equal_approx(enemy.get("health"), before), "the fallen do not fight")
	_expect(soldier.global_position.is_equal_approx(place), "nor walk")
	soldier.restore()
	_expect(
		soldier.is_alive() and soldier.global_position.is_zero_approx(), "he is back at his post"
	)
	_expect(is_equal_approx(soldier.health, soldier.max_health), "with full health")
	_expect(soldier.is_in_group(Soldier.SOLDIER_GROUP), "and is on the map again")
	enemy.free()
	soldier.free()


func _check_turret_site(post: Vector3) -> void:
	var site := Node3D.new()
	site.position = post + Vector3(0.1, 0.0, 3.0)
	site.add_to_group(TurretSite.GROUP)
	add_child(site)
	var soldier := _station(SWORDSMAN, 1, post)
	var enemy := _place_enemy(post + Vector3(0.0, 0.0, 6.0), TOUGH)
	enemy.set("move_speed", 0.0)
	var closest := INF
	for frame in STAGE_FRAMES - 5:
		await get_tree().physics_frame
		closest = minf(closest, soldier.global_position.distance_to(site.position))
	_expect(closest > 1.1, "a soldier walks around a turret, %.2f" % closest)
	_expect(enemy.get("health") < TOUGH, "and still finds the enemy")
	for node: Node in [site, soldier, enemy]:
		node.free()


func _open_game(map: StringName, level: int) -> Node:
	SavedCity.stage_level(&"barracks", level)
	RunManager.map = MapCatalog.new().get_definition(map)
	var game := GAME_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	await get_tree().process_frame
	return game


func _close_game(game: Node) -> void:
	RunManager.abort_run()
	get_tree().paused = false
	game.free()
	await get_tree().process_frame


func _get_soldiers() -> Array[Node]:
	return get_tree().get_nodes_in_group(Soldier.SOLDIER_GROUP)


func _check_garrison() -> void:
	var game := await _open_game(&"city_gate", 0)
	_expect(_get_soldiers().is_empty(), "no soldiers without barracks")
	await _close_game(game)
	game = await _open_game(&"city_gate", 10)
	var soldiers := _get_soldiers()
	_expect(soldiers.size() == 8, "the whole army defends, not %d" % soldiers.size())
	var posts: Dictionary[Vector3, bool] = {}
	for soldier: Soldier in soldiers:
		posts[soldier.global_position.snapped(Vector3.ONE)] = true
	_expect(posts.size() == 8, "everybody has a post")
	var first := soldiers[0] as Soldier
	first.take_damage(TOUGH)
	RunManager.elapsed = 16.0
	await _wait(3)
	_expect(not first.is_alive(), "the fallen miss the rest of the wave")
	var waves := get_tree().get_first_node_in_group("wave_manager")
	RunManager.elapsed = waves.get("waves")[1].start_time - 5.0
	await _wait(3)
	_expect(waves.call("is_resting"), "a pause begins")
	_expect(first.is_alive(), "the fallen return in the pause")
	await _close_game(game)


func _check_other_maps() -> void:
	for map: StringName in [&"cursed_forest", &"resource_valley"]:
		var game := await _open_game(map, 10)
		_expect(_get_soldiers().is_empty(), "no soldiers in %s" % map)
		await _close_game(game)


func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures.append(description)


func _finish() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	if _failures.is_empty():
		print("TEST_SOLDIERS OK")
	else:
		push_error("TEST_SOLDIERS FAILED: " + ", ".join(_failures))
	get_tree().quit(0 if _failures.is_empty() else 1)
