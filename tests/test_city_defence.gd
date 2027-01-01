extends Node3D

const TEST_SAVE := "user://test_city_defence.cfg"
const GAME_SCENE := preload("res://scenes/game/game.tscn")
const MATERIALS: Array[StringName] = [&"wood", &"stone", &"ore"]
const PLENTY := 5000
const WAVE_COUNT := 8
const SITE_COUNT := 6
const MUSTER_PLACES := 8
const ROOM_FOR_A_SOLDIER := 1.2
const SHORTEST_TOUCH := 48.0

var _failures: Array[String] = []
var _game: Node = null
var _waves: Node = null
var _gate: CityGate = null
var _hero: Node3D = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	SaveManager.save_path = TEST_SAVE
	await _check_map()
	await _check_waves()
	await _check_building()
	await _check_hints()
	await _check_gate_falls()
	await _check_hero_falls()
	await _check_victory()
	_finish()


func _start() -> void:
	SaveManager.reset_progress()
	SaveManager.add_gold(PLENTY)
	for id in MATERIALS:
		SavedMaterials.stage(id, PLENTY)
	RunManager.map = MapCatalog.new().get_definition(&"city_gate")
	_game = GAME_SCENE.instantiate()
	add_child(_game)
	_game.process_mode = Node.PROCESS_MODE_PAUSABLE
	await get_tree().process_frame
	_waves = get_tree().get_first_node_in_group("wave_manager")
	_gate = get_tree().get_first_node_in_group(CityGate.GATE_GROUP) as CityGate
	_hero = get_tree().get_first_node_in_group("player") as Node3D


func _close() -> void:
	RunManager.abort_run()
	get_tree().paused = false
	_game.free()
	await get_tree().process_frame


func _advance_to(seconds: float) -> void:
	RunManager.elapsed = seconds
	await get_tree().physics_frame
	await get_tree().process_frame
	await get_tree().process_frame


func _get_hud() -> Node:
	return _game.find_child("DefenceHud", true, false)


func _check_map() -> void:
	await _start()
	_expect(_gate != null and _gate.is_alive(), "the gate stands")
	_expect(get_tree().get_nodes_in_group(TurretSite.GROUP).size() == SITE_COUNT, "six sites")
	_expect(get_tree().get_nodes_in_group(&"enemy_entries").size() == 3, "three lanes")
	var places := get_tree().get_nodes_in_group(&"muster_places")
	_expect(places.size() == MUSTER_PLACES, "the muster area has eight places")
	await get_tree().physics_frame
	for place: Node3D in places:
		var is_free := Obstacles.is_free(get_world_3d(), place.global_position)
		_expect(is_free, "%s is free" % place.name)
		var in_front := place.global_position.z - _gate.global_position.z
		_expect(in_front > ROOM_FOR_A_SOLDIER, "%s is in front of the gate" % place.name)
	_expect(not RunManager.map.has_endless(), "a defence has no endless run")
	await _close()


func _check_waves() -> void:
	await _start()
	var spawner := _game.get_node("EnemySpawner")
	_expect(_waves.waves.size() == WAVE_COUNT, "there are eight waves")
	_expect(_waves.is_resting(), "the run starts with a pause")
	await _advance_to(_waves.waves[0].start_time + 0.1)
	_expect(not _waves.is_resting(), "the first wave attacks")
	spawner.set("_spawn_timer", 0.0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_expect(spawner.alive_count == 1, "enemies come, %d" % spawner.alive_count)
	for enemy in EnemyTargeting.get_living_enemies(get_tree()):
		_expect(enemy.global_position.z > 20.0, "enemies come from the far side")
	for index in range(1, WAVE_COUNT):
		var wave: WaveDefinition = _waves.waves[index]
		await _advance_to(wave.start_time - 0.5)
		_expect(_waves.is_resting(), "wave %d follows a pause" % (index + 1))
		var before: int = spawner.alive_count
		spawner.set("_spawn_timer", 0.0)
		await get_tree().physics_frame
		await get_tree().physics_frame
		_expect(spawner.alive_count <= before, "nobody comes in the pause")
	await _advance_to(_waves.waves[WAVE_COUNT - 1].start_time + 0.1)
	_expect(EnemyTargeting.is_alive(spawner.get_boss()), "the last wave brings the boss")
	_expect(not _waves.is_resting(), "no pause follows the last wave")
	var with_boss: int = spawner.alive_count
	spawner.set("_spawn_timer", 0.0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_expect(spawner.alive_count > with_boss, "the boss has an escort")
	await _close()


func _check_building() -> void:
	await _start()
	var hud := _get_hud()
	var button := hud.get_node("BuildButton") as Button
	var board := hud.get_node("TurretBoard") as TurretBoard
	_expect(not button.visible, "no button away from the sites")
	var site := get_tree().get_first_node_in_group(TurretSite.GROUP) as TurretSite
	_hero.global_position = site.global_position + Vector3(0.0, 0.0, 2.0)
	await get_tree().process_frame
	await get_tree().process_frame
	_expect(button.visible and button.size.y >= SHORTEST_TOUCH, "a button shows at a site")
	button.pressed.emit()
	_expect(board.visible and get_tree().paused, "the board stops the run")
	board.get_button(&"arrow_tower").pressed.emit()
	_expect(site.get_turret() != null, "the turret stands at once")
	_expect(board.get_button(&"arrow_tower").text == "Ausbauen", "it can be improved")
	_expect(board.get_button(&"frost_tower").text == "Umbauen", "it can be changed")
	BackNavigation.go_back()
	_expect(not board.visible and not get_tree().paused, "back closes the board")
	await _advance_to(_waves.waves[0].start_time + 1.0)
	_expect(not button.visible, "nobody builds during a wave")
	board.open(site)
	_expect(not board.visible, "the board stays closed during a wave")
	var id := site.id
	await _close()
	RunManager.map = MapCatalog.new().get_definition(&"city_gate")
	_expect(TurretYard.new().get_level(id) == 1, "the turret stays after the run")


func _check_hints() -> void:
	await _start()
	var bar := _get_hud().get_node("GateBox/GateBar") as HealthBar
	_expect(is_equal_approx(bar.value, bar.max_value), "the gate bar is full")
	_gate.take_damage(_gate.max_health * 0.5)
	_expect(is_equal_approx(bar.value, bar.max_value * 0.5), "the gate bar follows")
	_expect(not get_tree().get_nodes_in_group("waypoint_obstacles").is_empty(), "hints keep clear")
	var report := SiegeReport.new(_waves)
	_expect(report.get_title() == SiegeReport.PREPARATION, "the start is named")
	await _advance_to(_waves.waves[2].start_time + 1.0)
	_expect(report.get_title().begins_with("Welle 3/8"), "the wave is named")
	_expect("Gegner" in report.get_outlook(), "the enemies are counted")
	await _advance_to(_waves.waves[3].start_time - 1.0)
	_expect(report.get_title() == SiegeReport.REST, "the pause is named")
	await _close()


func _check_gate_falls() -> void:
	await _start()
	var gold := SaveManager.get_gold()
	var stone := SavedMaterials.get_amount(&"stone")
	var yard := TurretYard.new()
	SavedTurrets.stage(&"gate_left", yard.definitions[0].id, 2)
	for kill in 20:
		RunManager.register_kill()
	_gate.take_damage(INF)
	_expect(not RunManager.run_active and not RunManager.victory, "a fallen gate ends the run")
	_expect(RunManager.defeat_title == CityGate.DEFEAT_TITLE, "the result names the gate")
	_expect(_hero.is_alive(), "the hero lives")
	_expect(SaveManager.get_gold() >= gold, "no gold is lost")
	_expect(SavedMaterials.get_amount(&"stone") == stone, "no stone is won or lost")
	_expect(yard.get_level(&"gate_left") == 2, "turrets survive the defeat")
	await _close()


func _check_hero_falls() -> void:
	await _start()
	_hero.take_damage(INF)
	_expect(not RunManager.run_active and not RunManager.victory, "a fallen hero ends the run")
	_expect(RunManager.defeat_title == RunManager.HERO_FELL, "the result names the hero")
	await _close()


func _check_victory() -> void:
	await _start()
	var reward := RunManager.map.victory_materials
	var before: Dictionary[StringName, int] = {}
	for id in reward:
		before[id] = SavedMaterials.get_amount(id)
	var gold := SaveManager.get_gold()
	await _advance_to(_waves.waves[WAVE_COUNT - 1].start_time + 0.1)
	_game.get_node("EnemySpawner").get_boss().take_damage(INF)
	_expect(RunManager.victory, "the defence is won")
	_expect(SaveManager.get_gold() >= gold + RunManager.map.victory_gold, "gold is paid")
	_gate.take_damage(INF)
	for id in reward:
		var won := SavedMaterials.get_amount(id) - before[id]
		_expect(won == reward[id], "%d %s are won once, not %d" % [reward[id], id, won])
	var screen := _game.get_node("GameOverScreen")
	_expect(not screen.find_child("EndlessButton", true, false).visible, "no endless button")
	_expect(EquipmentInventory.new().items.size() > 0, "the boss drops gear")
	await _close()


func _finish() -> void:
	RunManager.map = MapCatalog.new().get_definition(&"cursed_forest")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	if _failures.is_empty():
		print("TEST_CITY_DEFENCE OK")
	else:
		push_error("TEST_CITY_DEFENCE FAILED: " + ", ".join(_failures))
	get_tree().quit(0 if _failures.is_empty() else 1)


func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures.append(description)
