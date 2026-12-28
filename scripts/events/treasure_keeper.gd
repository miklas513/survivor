extends Node3D
class_name TreasureKeeper

const CHEST_SCENE := preload("res://scenes/events/treasure_chest.tscn")
const LOOT_ORIGIN := "Aus der Schatztruhe"

@export var definition: TreasureDefinition
@export var spawner: Node3D

var chest: TreasureChest = null

var _appearance_times: Array[float] = []


func _ready() -> void:
	for window in definition.appearance_windows:
		_appearance_times.append(randf_range(window.x, window.y))


func get_appearance_times() -> Array[float]:
	return _appearance_times


func _physics_process(_delta: float) -> void:
	if not RunManager.run_active:
		return
	if chest != null:
		_forget_distant_chest()
	elif _is_due():
		_appearance_times.pop_front()
		spawn_chest()


func _is_due() -> bool:
	if _appearance_times.is_empty():
		if RunManager.endless:
			_appearance_times.append(RunManager.elapsed + definition.endless_interval)
		return false
	return RunManager.elapsed >= _appearance_times.front()


func spawn_chest() -> void:
	chest = CHEST_SCENE.instantiate() as TreasureChest
	chest.definition = definition
	chest.position = EventPlace.find_near(
		_get_hero(), definition.distance_min, definition.distance_max
	)
	chest.opened.connect(_on_opened)
	add_child(chest)
	for index in definition.guard_count:
		chest.add_guard(
			spawner.call("spawn_guard", _guard_place(index), definition.guard_health_mult)
		)
	GoalGuide.introduce(get_tree(), definition.goal)


func _guard_place(index: int) -> Vector3:
	var angle := TAU * index / definition.guard_count
	var offset := Vector3.BACK.rotated(Vector3.UP, angle) * definition.guard_radius
	return chest.position + Obstacles.find_free_offset(get_world_3d(), chest.position, offset)


func _forget_distant_chest() -> void:
	var distance := chest.global_position.distance_to(_get_hero().global_position)
	if distance <= definition.forget_distance:
		return
	for guard in chest.get_guards():
		spawner.call("dismiss", guard)
	chest.queue_free()
	chest = null
	_appearance_times.push_front(RunManager.elapsed + definition.return_seconds)


func _on_opened() -> void:
	chest = null
	_delay_next_chest()
	GameLog.write("treasure opened")
	get_tree().call_group("boss_loot", "drop_from_goal", LOOT_ORIGIN)


func _delay_next_chest() -> void:
	if _appearance_times.is_empty():
		return
	var earliest := RunManager.elapsed + definition.return_seconds
	_appearance_times[0] = maxf(_appearance_times[0], earliest)


func _get_hero() -> Node3D:
	return get_tree().get_first_node_in_group("player") as Node3D
