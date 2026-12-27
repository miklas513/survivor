extends Node3D

const TEST_SAVE_PATH := "user://test_maps_save.cfg"
const GAME_SCENE := preload("res://scenes/game/game.tscn")
const MAP_SELECT_SCENE := preload("res://scenes/map_select/map_select.tscn")
const FOREST := &"cursed_forest"
const MINE := &"forgotten_mine"
const MAPS: Array[StringName] = [FOREST, MINE, &"frozen_lands", &"inferno"]
const UNLOCK_QUESTS: Array[StringName] = [&"forest_boss", &"mine_boss", &"ice_boss"]
const MINIBOSS_TIME := 480.0
const BOSS_TIME := 600.0
const LARGEST_BOSS_WIDTH := 2.2
const TILE_SIZE := 80.0

var _failures: Array[String] = []
var _catalog := MapCatalog.new()


func _ready() -> void:
	_delete_test_save()
	SaveManager.save_path = TEST_SAVE_PATH
	SaveManager.reset_progress()

	_check_unlocking()
	for definition in _catalog.definitions:
		await _check_run_on(definition)
	for id in MAPS.slice(1):
		_check_paths(id)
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
	_expect(_locked_maps() == MAPS.slice(1), "only the forest is open at the start")
	for index in UNLOCK_QUESTS.size():
		SaveManager.stage_quest_progress(UNLOCK_QUESTS[index], 1)
		_expect(_locked_maps() == MAPS.slice(index + 2), "%s opens one map" % UNLOCK_QUESTS[index])


func _locked_maps() -> Array[StringName]:
	var screen := MAP_SELECT_SCENE.instantiate()
	add_child(screen)
	var locked := MAPS.filter(
		func(id: StringName) -> bool: return screen.get_play_button(id).disabled
	)
	screen.choose(_catalog.get_definition(MINE))
	_expect(RunManager.map.id == MINE, "choosing a map sets the map of the next run")
	screen.free()
	return locked


func _check_run_on(definition: MapDefinition) -> void:
	RunManager.map = definition
	var game := GAME_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame

	var terrain := game.get_node("EndlessMap")
	_expect(terrain.scene_file_path == definition.scene_path, "%s has its terrain" % definition.id)
	var spawner := game.get_node("EnemySpawner")
	var enemies: Array[EnemyDefinition] = spawner.get_definitions()
	var expected := _resource_count(definition.enemy_directory)
	_expect(enemies.size() == expected, "%s has only its own enemies" % definition.id)
	for enemy in enemies:
		_expect(ResourceLoader.exists(enemy.scene_path), "%s has a scene" % enemy.id)
	_expect(not spawner.get_available_definitions(0.0).is_empty(), "enemies come at the start")

	await _advance_to(MINIBOSS_TIME)
	var miniboss: Node3D = spawner.get_miniboss()
	_expect(miniboss.definition.id == definition.miniboss_id, "%s mini-boss" % definition.id)
	await _advance_to(BOSS_TIME)
	var boss: Node3D = spawner.get_boss()
	_expect(boss.scene_file_path.get_file().get_basename() == definition.boss_id, "final boss")
	boss.take_damage(INF)
	_expect(RunManager.victory, "%s can be won" % definition.id)
	_expect(definition.victory_achievement in RunManager.achievements, "own achievement")
	_expect(_shown_result(game) == definition.victory_text, "own victory text")
	get_tree().paused = false
	game.free()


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
	var offset := (first.position - second.position).abs()
	offset.x = minf(offset.x, TILE_SIZE - offset.x)
	offset.z = minf(offset.z, TILE_SIZE - offset.z)
	return offset.length() - _solid_radius(first) - _solid_radius(second)


func _solid_radius(prop: Node3D) -> float:
	var shape := prop.get_node("Solid/CollisionShape3D") as CollisionShape3D
	return (shape.shape as CylinderShape3D).radius * prop.scale.x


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
