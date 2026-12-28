extends Node

const MAX_PLACEMENT_ATTEMPTS := 24
const MIN_RUNNING_SPEED := 1.0
const AHEAD_SPREAD := PI / 3.0
const VIEW_MARGIN := 2.0

@export var player: Node3D
@export var leash_distance: float = 28.0
@export var return_radius_min: float = 20.0
@export var return_radius_max: float = 26.0


func _physics_process(_delta: float) -> void:
	for enemy in EnemyTargeting.get_living_enemies(get_tree()):
		if _is_left_behind(enemy):
			enemy.global_position = _pick_hidden_position(enemy.global_position.y)


func _is_left_behind(enemy: Node3D) -> bool:
	if enemy.is_in_group("anchored"):
		return false
	return enemy.global_position.distance_to(player.global_position) > leash_distance


func _pick_hidden_position(height: float) -> Vector3:
	var candidate := Vector3.ZERO
	for attempt in MAX_PLACEMENT_ATTEMPTS:
		var widening := float(attempt) / MAX_PLACEMENT_ATTEMPTS
		candidate = _random_position_ahead(height, lerpf(AHEAD_SPREAD, PI, widening))
		if _is_hidden(candidate) and Obstacles.is_free(player.get_world_3d(), candidate):
			break
	return candidate


func _is_hidden(candidate: Vector3) -> bool:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return true
	var nearer := candidate.move_toward(player.global_position, VIEW_MARGIN)
	return not (camera.is_position_in_frustum(candidate) or camera.is_position_in_frustum(nearer))


func _random_position_ahead(height: float, spread: float) -> Vector3:
	var radius := randf_range(return_radius_min, return_radius_max)
	var offset := _running_direction().rotated(Vector3.UP, randf_range(-spread, spread)) * radius
	return Vector3(player.global_position.x + offset.x, height, player.global_position.z + offset.z)


func _running_direction() -> Vector3:
	var runner := player as CharacterBody3D
	if runner == null or runner.velocity.length() < MIN_RUNNING_SPEED:
		return Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU)
	return runner.velocity.normalized()
