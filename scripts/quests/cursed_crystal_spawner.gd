extends Node3D

const CRYSTAL_SCENE_PATH := "res://scenes/quests/cursed_crystal.tscn"
const CRYSTAL_HEIGHT := 0.6
const MAX_ANGLE_JITTER := 0.25

@export var crystal_scene: PackedScene
@export var ring_radius_min: float = 4.0
@export var ring_radius_max: float = 5.5

var _spawned: Array[Node3D] = []


func _ready() -> void:
	if crystal_scene == null:
		crystal_scene = load(CRYSTAL_SCENE_PATH)
	if not QuestManager.crystals_requested.is_connected(_on_crystals_requested):
		QuestManager.crystals_requested.connect(_on_crystals_requested)


func spawn_crystals(count: int) -> int:
	if count <= 0 or crystal_scene == null:
		return 0
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		return 0

	var spawned := 0
	for i in count:
		var crystal := crystal_scene.instantiate() as Node3D
		if crystal == null:
			continue
		var angle := (
			TAU * float(i) / float(count) + randf_range(-MAX_ANGLE_JITTER, MAX_ANGLE_JITTER)
		)
		var radius := randf_range(ring_radius_min, ring_radius_max)
		add_child(crystal)
		var offset := Vector3(cos(angle), 0.0, sin(angle)) * radius
		var place := player.global_position
		place += Obstacles.find_free_offset(get_world_3d(), player.global_position, offset)
		crystal.global_position = place + Vector3.UP * CRYSTAL_HEIGHT
		_spawned.append(crystal)
		spawned += 1
	return spawned


func get_spawned_count() -> int:
	_prune_spawned()
	return _spawned.size()


func clear_crystals() -> void:
	for crystal in _spawned:
		if is_instance_valid(crystal):
			crystal.queue_free()
	_spawned.clear()


func _on_crystals_requested(count: int) -> void:
	spawn_crystals(count)


func _prune_spawned() -> void:
	var alive: Array[Node3D] = []
	for crystal in _spawned:
		if is_instance_valid(crystal) and not crystal.is_queued_for_deletion():
			alive.append(crystal)
	_spawned = alive
