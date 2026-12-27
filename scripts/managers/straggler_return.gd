extends Node

const MAX_PLACEMENT_ATTEMPTS := 16

@export var player: Node3D
@export var leash_distance: float = 40.0
@export var return_radius_min: float = 24.0
@export var return_radius_max: float = 30.0


func _physics_process(_delta: float) -> void:
	for enemy in EnemyTargeting.get_living_enemies(get_tree()):
		if _is_left_behind(enemy):
			enemy.global_position = _pick_hidden_position(enemy.global_position.y)


func _is_left_behind(enemy: Node3D) -> bool:
	return enemy.global_position.distance_to(player.global_position) > leash_distance


func _pick_hidden_position(height: float) -> Vector3:
	var camera := get_viewport().get_camera_3d()
	var candidate := _random_position_around_player(height)
	for attempt in MAX_PLACEMENT_ATTEMPTS:
		var is_hidden := camera == null or not camera.is_position_in_frustum(candidate)
		if is_hidden and Obstacles.is_free(player.get_world_3d(), candidate):
			break
		candidate = _random_position_around_player(height)
	return candidate


func _random_position_around_player(height: float) -> Vector3:
	var radius := randf_range(return_radius_min, return_radius_max)
	var offset := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * radius
	return Vector3(player.global_position.x + offset.x, height, player.global_position.z + offset.z)
