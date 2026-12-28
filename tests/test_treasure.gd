extends Node

const TEST_SAVE := "user://test_treasure.cfg"
const GAME_SCENE := preload("res://scenes/game/game.tscn")
const LETHAL_DAMAGE := 1000000.0

var _failures: Array[String] = []
var _game: Node = null
var _player: CharacterBody3D = null
var _keeper: TreasureKeeper = null
var _spawner: Node = null


func _ready() -> void:
	SaveManager.save_path = TEST_SAVE
	SaveManager.reset_progress()
	_game = GAME_SCENE.instantiate()
	add_child(_game)
	_player = get_tree().get_first_node_in_group("player")
	_player.set("max_health", 9999.0)
	_player.set("health", 9999.0)
	get_tree().call_group("weapons", "set_physics_process", false)
	_spawner = _game.get_node("EnemySpawner")
	_spawner.set_physics_process(false)
	_keeper = _game.get_node("TreasureKeeper")
	await _frames(2)
	_check_schedule()
	await _check_appearance()
	await _check_guards_wait()
	await _check_guards_return()
	await _check_reward()
	await _check_forgotten_chest()
	_finish()


func _check_schedule() -> void:
	var times := _keeper.get_appearance_times()
	_expect(times.size() == 2, "two chests per run")
	_expect(times[0] >= 120.0 and times[0] < times[1], "the chests come one after the other")
	_expect(times[1] < RunManager.RUN_DURATION, "both chests come before the boss")


func _check_appearance() -> void:
	_expect(_keeper.chest == null, "no chest at the start")
	RunManager.elapsed = _keeper.get_appearance_times()[0]
	await _frames(2)
	_expect(_keeper.chest != null, "the chest appears during a run")
	_expect(_guards().size() == _keeper.definition.guard_count, "guards stand around the chest")
	var distance := _keeper.chest.global_position.distance_to(_player.global_position)
	_expect(distance >= _keeper.definition.distance_min - 0.1, "the chest has to be reached")


func _check_guards_wait() -> void:
	var places := _guard_places()
	await _frames(20)
	_expect(_guard_places() == places, "guards wait while the hero is away")
	_player.global_position = _keeper.chest.global_position + Vector3(0.0, 0.0, 1.0)
	await _frames(60)
	_expect(_keeper.chest != null, "a guarded chest stays closed")
	_expect(_guard_places() != places, "guards attack a hero who comes close")


func _check_guards_return() -> void:
	var guards := _guards()
	guards[0].call("take_damage", 1.0)
	var health: float = guards[0].get("health")
	var away := _keeper.chest.global_position + Vector3(45.0, 0.0, 0.0)
	_player.global_position = away
	_game.get_node("CameraRig").global_position = away
	await _frames(20)
	for guard in guards:
		var distance := guard.global_position.distance_to(_keeper.chest.global_position)
		_expect(distance < 5.0, "a left behind guard goes back, is %.1f m away" % distance)
	_expect(is_equal_approx(guards[0].get("health"), health), "a guard keeps its wounds")
	_player.global_position = _keeper.chest.global_position + Vector3(20.0, 0.0, 0.0)
	var places := _guard_places()
	guards[0].call("take_damage", 1.0)
	await _frames(15)
	_expect(_guard_places() != places, "a shot from afar wakes the guards")


func _check_reward() -> void:
	var items := EquipmentInventory.new().items.size()
	var kills := RunManager.kills
	var chest := _keeper.chest
	for guard in _guards():
		guard.call("take_damage", LETHAL_DAMAGE)
	_expect(RunManager.kills == kills + _keeper.definition.guard_count, "guards count as kills")
	await _frames(5)
	_expect(EquipmentInventory.new().items.size() == items, "the chest waits for the hero")
	_player.global_position = chest.global_position
	await _frames(55)
	_expect(EquipmentInventory.new().items.size() == items + 1, "the chest gives one item")
	_expect(_keeper.chest == null, "the chest is used up")
	_expect(get_tree().get_nodes_in_group("treasure_chests").is_empty(), "its marker is gone")
	var loot := _game.get_node("BossLoot").call("get_dropped_names") as PackedStringArray
	_expect(loot.size() == 1, "the end screen lists the item")
	var next := _keeper.get_appearance_times()[0]
	_expect(next >= RunManager.elapsed + 19.0, "the next chest takes its time")


func _check_forgotten_chest() -> void:
	RunManager.level_up_active = false
	get_tree().paused = false
	_keeper.spawn_chest()
	var alive: int = _spawner.get("alive_count")
	var guards := _guards()
	_player.global_position += Vector3(0.0, 0.0, 200.0)
	await _frames(2)
	_expect(_keeper.chest == null, "a chest far away is given up")
	_expect(not is_instance_valid(guards[0]), "its guards leave with it")
	_expect(_spawner.get("alive_count") == alive - guards.size(), "they free their places")
	var next := _keeper.get_appearance_times()[0]
	_expect(next > RunManager.elapsed and next < RunManager.elapsed + 30.0, "it comes back soon")
	_keeper.get_appearance_times().clear()
	await _frames(2)
	_expect(_keeper.get_appearance_times().is_empty(), "a normal run has no third chest")
	RunManager.endless = true
	await _frames(2)
	_expect(_keeper.get_appearance_times().size() == 1, "endless mode keeps bringing chests")


func _guards() -> Array[Node3D]:
	return _keeper.chest.get_guards()


func _guard_places() -> PackedVector3Array:
	var places := PackedVector3Array()
	for guard in _guards():
		places.append(guard.global_position)
	return places


func _frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _finish() -> void:
	RunManager.abort_run()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	if _failures.is_empty():
		print("TEST_TREASURE OK")
	else:
		push_error("TEST_TREASURE FAILED: " + ", ".join(_failures))
	get_tree().quit(0 if _failures.is_empty() else 1)
