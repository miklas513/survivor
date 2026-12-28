extends Node3D
class_name MissionBoard

signal mission_changed
signal mission_finished(mission: MissionDefinition, successful: bool)

const MISSION_DIRECTORY := "res://data/missions"
const PORTAL_SCENE := preload("res://scenes/events/portal.tscn")
const CIRCLE_SCENE := preload("res://scenes/events/charge_circle.tscn")
const BEACON_SCENE := preload("res://scenes/events/goal_beacon.tscn")
const LOOT_ORIGIN := "Bonus aus dem Auftrag"
const REWARD_ICON := preload("res://assets/icons/coin.svg")
const FAILURE_ICON := preload("res://assets/icons/skull.svg")

@export var first_mission_seconds: float = 80.0
@export var mission_interval: float = 105.0
@export var last_mission_start: float = 500.0
@export var distance_min: float = 9.0
@export var distance_max: float = 16.0

var mission: MissionDefinition = null
var time_left: float = 0.0

var _until_next: float = 0.0
var _progress: float = 0.0
var _kills_at_start: int = 0
var _last_health: float = 0.0
var _circle: ChargeCircle = null
var _upcoming: Array[MissionDefinition] = []


func _ready() -> void:
	_until_next = first_mission_seconds


func _physics_process(delta: float) -> void:
	if not RunManager.run_active:
		return
	if mission != null:
		_continue_mission(delta)
		return
	_until_next -= delta
	if _until_next <= 0.0 and _may_start():
		start(_pick_mission())


func _may_start() -> bool:
	return RunManager.endless or RunManager.elapsed < last_mission_start


func start(definition: MissionDefinition) -> void:
	mission = definition
	time_left = definition.time_limit
	_until_next = mission_interval
	_progress = 0.0
	_prepare_objective()
	GoalGuide.introduce(get_tree(), definition.goal)
	mission_changed.emit()


func get_progress() -> int:
	return mini(int(_progress), mission.target)


func _pick_mission() -> MissionDefinition:
	if _upcoming.is_empty():
		_upcoming.assign(ResourceDirectory.load_of_type(MISSION_DIRECTORY, MissionDefinition))
		_upcoming.shuffle()
	return _upcoming.pop_back()


func _prepare_objective() -> void:
	match mission.objective:
		MissionDefinition.OBJECTIVE_PORTALS:
			for i in mission.target:
				_open_portal()
		MissionDefinition.OBJECTIVE_KILLS:
			_kills_at_start = RunManager.kills
		MissionDefinition.OBJECTIVE_UNHURT:
			_last_health = _get_hero().get("health")
		MissionDefinition.OBJECTIVE_CIRCLE:
			_draw_circle()
		_:
			push_error("MissionBoard: unknown objective '%s'" % mission.objective)


func _open_portal() -> void:
	var portal := PORTAL_SCENE.instantiate() as Node3D
	portal.position = EventPlace.find_near(_get_hero(), distance_min, distance_max)
	add_child(portal)
	var wave_manager := get_tree().get_first_node_in_group("wave_manager")
	var wave := wave_manager.get("current_wave") as WaveDefinition if wave_manager != null else null
	portal.call(
		"setup", (wave.difficulty if wave != null else 1.0) * RunManager.get_health_factor()
	)
	portal.connect("died", func() -> void: _progress += 1.0)


func _draw_circle() -> void:
	_circle = CIRCLE_SCENE.instantiate() as ChargeCircle
	_circle.charge_seconds = mission.target
	_circle.position = EventPlace.find_near(_get_hero(), distance_min, distance_max)
	_circle.add_to_group("mission_goals")
	add_child(_circle)
	_circle.set_color(mission.goal.color)
	var beacon := BEACON_SCENE.instantiate() as GoalBeacon
	_circle.add_child(beacon)
	beacon.show_as(mission.goal.icon, mission.goal.color)


func _continue_mission(delta: float) -> void:
	time_left -= delta
	_measure_progress(delta)
	if _progress >= mission.target:
		_finish(true)
	elif time_left <= 0.0:
		_finish(false)


func _measure_progress(delta: float) -> void:
	match mission.objective:
		MissionDefinition.OBJECTIVE_KILLS:
			_progress = RunManager.kills - _kills_at_start
		MissionDefinition.OBJECTIVE_UNHURT:
			_count_unhurt_time(delta)
		MissionDefinition.OBJECTIVE_CIRCLE:
			_progress = _circle.charge


func _count_unhurt_time(delta: float) -> void:
	var health: float = _get_hero().get("health")
	_progress = 0.0 if health < _last_health else _progress + delta
	_last_health = health


func _finish(successful: bool) -> void:
	var finished := mission
	mission = null
	_circle = null
	_remove_goals()
	_announce(finished, successful)
	mission_changed.emit()
	mission_finished.emit(finished, successful)
	if successful:
		_grant_reward(finished)


func _remove_goals() -> void:
	for child in get_children():
		if child.is_in_group("mission_goals"):
			child.queue_free()


func _grant_reward(finished: MissionDefinition) -> void:
	RunManager.add_bonus_gold(finished.reward_gold)
	if finished.reward_upgrade:
		RunManager.grant_boss_reward()
	if randf() < finished.item_chance:
		get_tree().call_group("boss_loot", "drop_from_goal", LOOT_ORIGIN)


func _announce(finished: MissionDefinition, successful: bool) -> void:
	var title := "Auftrag erfüllt!" if successful else "Auftrag gescheitert"
	var text := finished.get_reward_text() if successful else finished.title
	var icon: Texture2D = REWARD_ICON if successful else FAILURE_ICON
	get_tree().call_group("announcements", "announce", icon, title, text)


func _get_hero() -> Node3D:
	return get_tree().get_first_node_in_group("player") as Node3D
