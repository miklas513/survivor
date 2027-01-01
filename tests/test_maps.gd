extends Node3D

const TEST_SAVE_PATH := "user://test_maps_save.cfg"
const GAME_SCENE := preload("res://scenes/game/game.tscn")
const MAP_SELECT_SCENE := preload("res://scenes/map_select/map_select.tscn")
const FOREST := &"cursed_forest"
const MINE := &"forgotten_mine"
const VALLEY := &"resource_valley"
const CITY := &"city_gate"
const UNLOCKED_BY := {
	&"forest_boss": [MINE],
	&"mine_boss": [&"frozen_lands", &"poison_swamp"],
	&"swamp_boss": [&"desert_tombs"],
	&"ice_boss": [&"inferno"],
	&"inferno_boss": [&"haunted_castle"],
	&"castle_boss": [&"shadow_realm"],
}
const SKELETON_SCENE := preload("res://scenes/enemies/skeleton.tscn")
const LARGEST_BOSS_WIDTH := 2.2
const TILE_SIZE := 80.0
const FOOTPRINT_STEPS := 10

var _failures: Array[String] = []
var _catalog := MapCatalog.new()


func _ready() -> void:
	_delete_test_save()
	SaveManager.save_path = TEST_SAVE_PATH
	SaveManager.reset_progress()

	_check_unlocking()
	for definition in _catalog.definitions:
		if not definition.is_expedition():
			await _check_run_on(definition)
	for definition in _catalog.definitions:
		if definition.id != FOREST:
			_check_paths(definition.id)
	await _check_hazards()
	for kind: StringName in [&"shards", &"nova", &"rain"]:
		await _check_boss_attack(kind)

	RunManager.map = _catalog.get_definition(FOREST)
	RunManager.abort_run()
	SaveManager.save_path = SaveManager.DEFAULT_SAVE_PATH
	SaveManager.load_game()
	_delete_test_save()
	if _failures.is_empty():
		print("TEST_MAPS OK")
	else:
		push_error("TEST_MAPS FAILED: " + ", ".join(_failures))


func _check_unlocking() -> void:
	var locked := _locked_maps()
	_expect(locked.size() == _catalog.definitions.size() - 3, "three maps are open")
	for id: StringName in [FOREST, VALLEY, CITY]:
		_expect(id not in locked, "%s is open" % id)
	for quest: StringName in UNLOCKED_BY:
		SaveManager.stage_quest_progress(quest, 1)
		for id: StringName in UNLOCKED_BY[quest]:
			_expect(id in locked, "%s waits for %s" % [id, quest])
			locked.erase(id)
		_expect(_locked_maps() == locked, "%s opens the right maps" % quest)


func _locked_maps() -> Array[StringName]:
	var screen := MAP_SELECT_SCENE.instantiate()
	add_child(screen)
	var locked: Array[StringName] = []
	for definition in _catalog.definitions:
		if screen.get_play_button(definition.id).disabled:
			locked.append(definition.id)
	screen.choose(_catalog.get_definition(MINE))
	_expect(RunManager.map.id == MINE, "choosing a map sets the map of the next run")
	screen.free()
	return locked


func _check_run_on(definition: MapDefinition) -> void:
	RunManager.map = definition
	var game := GAME_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame

	_expect(_has_terrain(game, definition), "%s has its terrain" % definition.id)
	var spawner := game.get_node("EnemySpawner")
	var enemies: Array[EnemyDefinition] = spawner.get_definitions()
	var expected := _resource_count(definition.enemy_directory)
	_expect(enemies.size() == expected, "%s has only its own enemies" % definition.id)
	for enemy in enemies:
		_expect(ResourceLoader.exists(enemy.scene_path), "%s has a scene" % enemy.id)
	_expect(not spawner.get_available_definitions(0.0).is_empty(), "enemies come at the start")

	await _advance_to(_find_start(definition, WaveDefinition.KIND_MINIBOSS))
	var miniboss: Node3D = spawner.get_miniboss()
	_expect(miniboss.definition.id == definition.miniboss_id, "%s mini-boss" % definition.id)
	await _advance_to(_find_start(definition, WaveDefinition.KIND_BOSS))
	var boss: Node3D = spawner.get_boss()
	_expect(boss.scene_file_path.get_file().get_basename() == definition.boss_id, "final boss")
	boss.take_damage(INF)
	_expect(RunManager.victory, "%s can be won" % definition.id)
	_expect(definition.victory_achievement in RunManager.achievements, "own achievement")
	_expect(_shown_result(game) == definition.victory_text, "own victory text")
	get_tree().paused = false
	game.free()


func _has_terrain(game: Node, definition: MapDefinition) -> bool:
	return game.get_children().any(
		func(child: Node) -> bool: return child.scene_file_path == definition.scene_path
	)


func _find_start(definition: MapDefinition, kind: StringName) -> float:
	for wave in ResourceDirectory.load_of_type(definition.wave_directory, WaveDefinition):
		if wave.wave_kind == kind:
			return wave.start_time
	_failures.append("%s has no %s wave" % [definition.id, kind])
	return 0.0


func _shown_result(game: Node) -> String:
	return game.get_node("GameOverScreen/Center/Panel/VBox/Subtitle").text


func _resource_count(directory: String) -> int:
	var files := Array(DirAccess.get_files_at(directory))
	return files.filter(func(file: String) -> bool: return file.get_extension() == "tres").size()


func _advance_to(seconds: float) -> void:
	RunManager.elapsed = seconds
	await get_tree().process_frame
	await get_tree().process_frame


func _check_paths(id: StringName) -> void:
	var terrain: Node = load(_catalog.get_definition(id).scene_path).instantiate()
	var props: Array[Node3D] = []
	props.assign(terrain.get_node("Props").get_children())
	for first in props:
		for second in props:
			if first != second:
				var gap := _gap_between(first, second)
				_expect(gap > LARGEST_BOSS_WIDTH, "%s-%s %.1f" % [first.name, second.name, gap])
	terrain.free()


func _gap_between(first: Node3D, second: Node3D) -> float:
	var gap := INF
	for here in _footprint(first):
		for there in _footprint(second):
			var offset := Vector2(here.x - there.x, here.y - there.y).abs()
			offset = offset.min(Vector2.ONE * TILE_SIZE - offset)
			gap = minf(gap, offset.length() - here.z - there.z)
	return gap


func _footprint(prop: Node3D) -> Array[Vector3]:
	var shape := (prop.get_node("Solid/CollisionShape3D") as CollisionShape3D).shape
	if shape is CylinderShape3D:
		return [Vector3(prop.position.x, prop.position.z, shape.radius * prop.scale.x)]
	var circles: Array[Vector3] = []
	var radius: float = shape.size.z * 0.5
	var reach: float = shape.size.x * 0.5 - radius
	for step in FOOTPRINT_STEPS + 1:
		var place := (
			prop.transform * Vector3(lerpf(-reach, reach, step / float(FOOTPRINT_STEPS)), 0, 0)
		)
		circles.append(Vector3(place.x, place.z, radius))
	return circles


func _check_hazards() -> void:
	RunManager.start_run()
	var player: Node3D = load("res://scenes/player/player.tscn").instantiate()
	add_child(player)
	await get_tree().physics_frame
	var enemy: Node3D = SKELETON_SCENE.instantiate()
	enemy.position = Vector3(1.4, 0.0, 0.0)
	add_child(enemy)
	var pool: Node3D = load("res://scenes/hazards/toxic_pool.tscn").instantiate()
	var mud: Node3D = load("res://scenes/hazards/mud_pool.tscn").instantiate()
	player.add_child(pool)
	player.add_child(mud)
	var life: float = player.health
	for i in 3:
		await get_tree().physics_frame
	_expect(player.health < life, "poison hurts the hero")
	_expect(enemy.health < enemy.max_health, "poison hurts enemies")
	_expect(player._slow_factor < 1.0, "mud slows the hero")
	pool.free()
	mud.free()
	enemy.free()
	await _check_sandstorm(player)
	await _check_walls(player)
	player.free()


func _check_sandstorm(player: Node3D) -> void:
	var storm: Node = load("res://scenes/hazards/sandstorm.tscn").instantiate()
	storm.calm_seconds = 0.05
	storm.warning_seconds = 0.05
	storm.storm_seconds = 0.2
	add_child(storm)
	var start := player.global_position
	for i in 12:
		await get_tree().physics_frame
	_expect(player.global_position.distance_to(start) > 0.1, "the storm pushes the hero")
	for i in 14:
		await get_tree().physics_frame
	_expect(player.wind == Vector3.ZERO, "the storm ends")
	storm.free()


func _check_walls(player: Node3D) -> void:
	player.global_position = Vector3.ZERO
	var wall: Node3D = load("res://scenes/game/castle_wall.tscn").instantiate()
	wall.position = Vector3(0.0, 0.0, 2.0)
	add_child(wall)
	var walker: Node3D = SKELETON_SCENE.instantiate()
	walker.position = Vector3(1.0, 0.0, 4.0)
	walker.set("move_speed", 8.0)
	add_child(walker)
	walker.set("move_speed", 8.0)
	for i in 150:
		await get_tree().physics_frame
	var distance := walker.global_position.distance_to(player.global_position)
	_expect(distance < 1.6, "enemies walk around walls: %.1f" % distance)
	walker.free()
	wall.free()


func _check_boss_attack(kind: StringName) -> void:
	RunManager.start_run()
	var player := Node3D.new()
	player.set_script(load("res://tests/helpers/dummy_player.gd"))
	add_child(player)
	var queen: Node3D = load("res://scenes/bosses/crystal_queen.tscn").instantiate()
	queen.set("attack_rotation", [kind] as Array[StringName])
	queen.set("shard_count", 64)
	for telegraph: String in ["shard_telegraph", "nova_telegraph", "rain_telegraph"]:
		queen.set(telegraph, 0.05)
	add_child(queen)
	queen.global_position = Vector3(5.0, 0.0, 0.0)
	queen.call("force_attack", kind)
	for i in 6:
		await get_tree().physics_frame
	var expected := {
		&"shards": queen.shard_damage, &"nova": queen.nova_damage, &"rain": queen.spike_damage
	}
	var damage: float = player.damage_taken
	_expect(damage >= expected[kind], "%s hits a player who stays, %.0f" % [kind, damage])
	player.free()
	queen.free()


func _delete_test_save() -> void:
	if FileAccess.file_exists(TEST_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH))


func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures.append(description)
