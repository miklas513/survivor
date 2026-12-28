extends Node

const TEST_SAVE := "user://test_goals.cfg"
const GAME_SCENE := preload("res://scenes/game/game.tscn")
const WINDOW_SIZE := Vector2i(1600, 720)
const SHRINE := preload("res://data/shrines/haste.tres")
const SHADOW_REALM := preload("res://data/maps/shadow_realm.tres")
const FAR_SIDES: Dictionary[Vector3, Vector2] = {
	Vector3(-60.0, 0.0, 0.0): Vector2.LEFT,
	Vector3(60.0, 0.0, 0.0): Vector2.RIGHT,
	Vector3(0.0, 0.0, -60.0): Vector2.UP,
	Vector3(0.0, 0.0, 9.5): Vector2.DOWN,
	Vector3(0.0, 0.0, 50.0): Vector2.DOWN,
}
const RING_DIRECTIONS := 32
const RING_DISTANCE := 45.0
const CROWD_SIZE := 6
const DIRECTION_TOLERANCE := 0.95

var _failures: Array[String] = []
var _game: Node = null
var _player: Node3D = null
var _keeper: Node = null
var _waypoints: GoalWaypoints = null


func _ready() -> void:
	SaveManager.save_path = TEST_SAVE
	SaveManager.reset_progress()
	get_window().size = WINDOW_SIZE
	RunManager.map = SHADOW_REALM
	_start_game()
	await _frames(3)
	await _check_hints()
	await _check_waypoint_sides()
	await _check_waypoints_avoid_controls()
	await _check_crowded_waypoints()
	await _check_goal_light()
	await _check_shrine_limit()
	await _check_mission_goals()
	await _check_mission_items()
	_finish()


func _start_game() -> void:
	_game = GAME_SCENE.instantiate()
	add_child(_game)
	_player = get_tree().get_first_node_in_group("player")
	_player.set("max_health", 9999.0)
	_player.set("health", 9999.0)
	_game.get_node("EnemySpawner").set_physics_process(false)
	_keeper = _game.get_node("ShrineKeeper")
	_waypoints = _game.get_node("HUD/GoalWaypoints")


func _check_hints() -> void:
	var banner := _game.get_node("HUD/UltraBanner") as Control
	var shrine := _spawn_shrine(Vector3(5.0, 0.0, 0.0))
	_expect(banner.visible, "the first shrine is explained")
	_expect(_banner_title() == "Ein Schrein ist erwacht!", "the hint names the shrine")
	_expect(SaveManager.is_discovered(&"goal_shrine"), "the save remembers the hint")
	shrine.free()
	banner.hide()
	_spawn_shrine(Vector3(5.0, 0.0, 0.0)).free()
	_expect(not banner.visible, "a known shrine is not explained again")
	banner.call("announce", SHRINE.icon, "Eins", "")
	banner.call("announce", SHRINE.icon, "Zwei", "")
	_expect(_banner_title() == "Eins", "a second message does not replace the first")
	banner.call("_show_next")
	_expect(_banner_title() == "Zwei", "the second message follows")
	banner.call("_show_next")
	await get_tree().process_frame


func _check_waypoint_sides() -> void:
	var shrine := _spawn_shrine(Vector3(5.0, 0.0, 0.0))
	await _frames(2)
	_expect(_waypoints.get_waypoints().is_empty(), "a visible goal needs no waypoint")
	for offset in FAR_SIDES:
		shrine.global_position = _player.global_position + offset
		await _frames(2)
		var found := _waypoints.get_waypoints()
		if found.size() != 1:
			_failures.append("one waypoint for a goal at %s, found %d" % [offset, found.size()])
			continue
		var alignment := found[0].direction.dot(FAR_SIDES[offset])
		_expect(alignment > DIRECTION_TOLERANCE, "the waypoint points to %s" % offset)
		_expect(found[0].distance == roundi(offset.length()), "distance of %s" % offset)
		var from_middle := found[0].center - Vector2(WINDOW_SIZE) * 0.5
		_expect(from_middle.dot(FAR_SIDES[offset]) > 0.0, "the waypoint sits towards %s" % offset)
	shrine.free()


func _check_waypoints_avoid_controls() -> void:
	(_game.get_node("TouchControls") as CanvasLayer).show()
	(_game.get_node("HUD/BossBox") as Control).show()
	(_game.get_node("HUD/MissionPanel") as Control).set_process(false)
	(_game.get_node("HUD/MissionPanel") as Control).show()
	_game.get_node("HUD").set_process(false)
	var controls: Array[Node] = [
		_game.get_node("TouchControls/Root/Joystick"),
		_game.get_node("TouchControls/Root/DashButton"),
	]
	for control_name: String in [
		"PauseButton", "Minimap", "BossBox", "TimerPanel", "GoldLabel", "HPBox", "MissionPanel"
	]:
		controls.append(_game.get_node("HUD/" + control_name))
	var shrine := _spawn_shrine(Vector3.ZERO)
	for step in RING_DIRECTIONS:
		var side := Vector3.BACK.rotated(Vector3.UP, TAU * step / RING_DIRECTIONS)
		shrine.global_position = _player.global_position + side * RING_DISTANCE
		await _frames(1)
		var found := _waypoints.call("_find_waypoints") as Array[GoalWaypoint]
		_expect(found.size() == 1, "a waypoint for direction %d" % step)
		for waypoint in found:
			_expect_on_screen(waypoint)
			for control: Control in controls:
				var covers := control.get_global_rect().intersects(_area_of(waypoint))
				_expect(not covers, "waypoint %d leaves %s free" % [step, control.name])
	shrine.free()
	(_game.get_node("HUD/MissionPanel") as Control).hide()
	(_game.get_node("HUD/BossBox") as Control).hide()


func _check_crowded_waypoints() -> void:
	var shrines: Array[Node3D] = []
	for index in CROWD_SIZE:
		shrines.append(_spawn_shrine(Vector3(40.0, 0.0, index)))
	await _frames(1)
	var found := _waypoints.call("_find_waypoints") as Array[GoalWaypoint]
	_expect(found.size() == CROWD_SIZE, "every goal has a waypoint")
	for index in found.size():
		_expect_on_screen(found[index])
		for other in index:
			var overlaps := _area_of(found[index]).intersects(_area_of(found[other]))
			_expect(not overlaps, "waypoints %d and %d stay apart" % [other, index])
	for shrine in shrines:
		shrine.free()


func _check_goal_light() -> void:
	var darkness := get_tree().root.find_child("Darkness", true, false)
	await _frames(2)
	_expect(darkness.call("_get_sources").front() is not GoalBeacon, "only lanterns shine")
	var shrine := _spawn_shrine(Vector3(5.0, 0.0, 0.0))
	_expect(darkness.call("_get_sources").front() is GoalBeacon, "goals shine first in the dark")
	shrine.free()


func _check_shrine_limit() -> void:
	var left_behind := _spawn_shrine(Vector3(40.0, 0.0, 0.0))
	var near := _spawn_shrine(Vector3(20.0, 0.0, 0.0))
	_keeper.set("_until_next", 0.0)
	await _physics_frames(2)
	_expect(not is_instance_valid(left_behind), "a left behind shrine makes room")
	_expect(is_instance_valid(near), "a near shrine stays")
	_expect(_keeper.get_child_count() == 2, "a new shrine appears")
	for shrine in _keeper.get_children():
		shrine.free()


func _check_mission_goals() -> void:
	var board: MissionBoard = _game.get_node("MissionBoard")
	for file_name in ResourceLoader.list_directory(MissionBoard.MISSION_DIRECTORY):
		if file_name.get_extension() == "tres":
			var resource := load(MissionBoard.MISSION_DIRECTORY.path_join(file_name))
			_expect(resource is MissionDefinition, "%s is a mission" % file_name)
	board.start(load("res://data/missions/destroy_portals.tres"))
	_expect(get_tree().get_nodes_in_group("goal_beacons").size() == 3, "portals have beacons")
	for portal in get_tree().get_nodes_in_group("mission_goals"):
		portal.call("take_damage", 100000.0)
	await _physics_frames(2)
	_expect(get_tree().get_nodes_in_group("goal_beacons").is_empty(), "beacons go out")
	var crystals := board.get_children().filter(
		func(child: Node) -> bool: return child.is_in_group("pickups")
	)
	_expect(crystals.size() >= 3, "the XP of the portals stays")
	RunManager.consume_level_up()
	board.start(load("res://data/missions/hold_circle.tres"))
	_expect(get_tree().get_nodes_in_group("goal_beacons").size() == 1, "the circle has a beacon")
	board.call("_finish", false)
	await _physics_frames(2)


func _check_mission_items() -> void:
	var board := _game.get_node("MissionBoard")
	var mission := load("res://data/missions/hunt.tres") as MissionDefinition
	_expect(is_equal_approx(mission.item_chance, 0.35), "missions may give an item")
	var generous := mission.duplicate() as MissionDefinition
	generous.item_chance = 1.0
	var stingy := mission.duplicate() as MissionDefinition
	stingy.item_chance = 0.0
	var items := EquipmentInventory.new().items.size()
	board.call("_grant_reward", stingy)
	_expect(EquipmentInventory.new().items.size() == items, "no luck, no item")
	board.call("_grant_reward", generous)
	_expect(EquipmentInventory.new().items.size() == items + 1, "luck gives one item")


func _spawn_shrine(offset: Vector3) -> Node3D:
	var shrine := _keeper.call("spawn_shrine", SHRINE) as Node3D
	shrine.global_position = _player.global_position + offset
	return shrine


func _banner_title() -> String:
	return (_game.get_node("HUD/UltraBanner").get("_name_label") as Label).text


func _area_of(waypoint: GoalWaypoint) -> Rect2:
	return Rect2(waypoint.center, Vector2.ZERO).grow(GoalWaypoints.EXTENT)


func _expect_on_screen(waypoint: GoalWaypoint) -> void:
	var screen := get_viewport().get_visible_rect()
	_expect(screen.encloses(_area_of(waypoint)), "waypoint at %s fits" % waypoint.center)


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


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
		print("TEST_GOALS OK")
	else:
		push_error("TEST_GOALS FAILED: " + ", ".join(_failures))
	get_tree().quit(0 if _failures.is_empty() else 1)
