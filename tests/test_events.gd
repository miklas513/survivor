extends Node

const TEST_SAVE := "user://test_events.cfg"

var _failures: Array[String] = []
var _game: Node = null
var _player: Node3D = null


func _ready() -> void:
	SaveManager.save_path = TEST_SAVE
	SaveManager.reset_progress()
	_game = load("res://scenes/game/game.tscn").instantiate()
	add_child(_game)
	_player = get_tree().get_first_node_in_group("player")
	_player.set("max_health", 9999.0)
	_player.set("health", 5000.0)
	_game.get_node("EnemySpawner").set("max_alive", 0)
	_game.get_node("EnemySpawner").set_physics_process(false)
	await get_tree().physics_frame
	await _check_shrines()
	await _check_missions()
	_finish()


func _check_shrines() -> void:
	var keeper := _game.get_node("ShrineKeeper")
	var gold := RunManager.gold
	await _claim(keeper, "wealth")
	_expect(RunManager.gold >= gold + 40, "wealth pays gold")
	_expect(_game.get_node("HUD/UltraBanner").visible, "the HUD announces the shrine")
	var health: float = _player.get("health")
	await _claim(keeper, "life")
	_expect(float(_player.get("health")) > health + 3000.0, "life heals")
	var damage: float = _player.get("damage_mult")
	await _claim(keeper, "power")
	_expect(is_equal_approx(_player.get("damage_mult"), damage + 0.5), "power boosts damage")
	keeper.call("_end_old_boosts", 31.0)
	_expect(is_equal_approx(_player.get("damage_mult"), damage), "the boost ends")
	var xp := RunManager.xp
	await _claim(keeper, "wisdom")
	_expect(RunManager.xp > xp or RunManager.level > 1, "wisdom gives XP")


func _claim(keeper: Node, id: String) -> void:
	var shrine: Shrine = keeper.call("spawn_shrine", load("res://data/shrines/%s.tres" % id))
	var circle: ChargeCircle = shrine.get_node("ChargeCircle")
	circle.charge_seconds = 0.1
	await _physics_frames(12)
	_expect(is_instance_valid(shrine), "%s waits for the hero" % id)
	shrine.global_position = _player.global_position
	await _physics_frames(12)
	_expect(not is_instance_valid(shrine), "%s is used up" % id)


func _check_missions() -> void:
	var board: MissionBoard = _game.get_node("MissionBoard")
	var results: Array[bool] = []
	board.mission_finished.connect(
		func(_mission: MissionDefinition, successful: bool) -> void: results.append(successful)
	)
	board.start(_mission("destroy_portals"))
	var portals := get_tree().get_nodes_in_group("mission_goals")
	_expect(portals.size() == 3, "three portals open")
	_expect(_game.get_node("HUD/MissionPanel").visible, "the HUD shows the mission")
	for portal in portals:
		portal.call("take_damage", 100000.0)
	await _physics_frames(2)
	_expect(results == [true], "destroyed portals finish the mission")
	_expect(RunManager.level_up_active, "portals reward an upgrade")
	RunManager.consume_level_up()
	board.start(_mission("hunt"))
	RunManager.kills += 45
	await _physics_frames(2)
	_expect(results == [true, true], "kills finish the hunt")
	board.start(_mission("untouched"))
	board.set("_progress", 10.0)
	_player.call("suffer", 5.0)
	await _physics_frames(2)
	_expect(board.get_progress() == 0, "damage restarts the unhurt mission")
	board.time_left = 0.0
	await _physics_frames(2)
	_expect(results == [true, true, false], "a mission fails when time runs out")
	board.start(_mission("hold_circle"))
	var circle: ChargeCircle = get_tree().get_first_node_in_group("mission_goals")
	circle.charge = 14.95
	circle.global_position = _player.global_position
	await _physics_frames(8)
	_expect(results == [true, true, false, true], "holding the circle finishes the mission")
	RunManager.consume_level_up()


func _mission(id: String) -> MissionDefinition:
	return load("res://data/missions/%s.tres" % id)


func _physics_frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _finish() -> void:
	RunManager.abort_run()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	if _failures.is_empty():
		print("TEST_EVENTS OK")
	else:
		push_error("TEST_EVENTS FAILED: " + ", ".join(_failures))
	get_tree().quit(0 if _failures.is_empty() else 1)
