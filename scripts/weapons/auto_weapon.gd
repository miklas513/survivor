extends Node3D
class_name AutoWeapon

const MIN_STAT_MULTIPLIER := 0.1
const MIN_AIM_DISTANCE_SQUARED := 0.0001
const TWO_PROJECTILES_LEVEL := 3
const THREE_PROJECTILES_LEVEL := 5

var _weapon_level: int = 1

@onready var _player := get_parent() as Node3D


func get_weapon_level() -> int:
	return _weapon_level


func _level_bonus(bonus_per_level: float) -> float:
	return bonus_per_level * float(_weapon_level - 1)


func _damage_mult() -> float:
	return _player_multiplier(&"damage_mult")


func _attack_speed_mult() -> float:
	return _player_multiplier(&"attack_speed_mult")


func _player_multiplier(stat: StringName) -> float:
	var value: Variant = _player.get(stat)
	if value is float:
		return maxf(MIN_STAT_MULTIPLIER, value)
	return 1.0


func _projectile_count() -> int:
	if _weapon_level >= THREE_PROJECTILES_LEVEL:
		return 3
	if _weapon_level >= TWO_PROJECTILES_LEVEL:
		return 2
	return 1


func _horizontal_direction_to(target: Node3D) -> Vector3:
	var offset := target.global_position - global_position
	offset.y = 0.0
	if offset.length_squared() < MIN_AIM_DISTANCE_SQUARED:
		return Vector3.ZERO
	return offset.normalized()


func _fan_directions(direction: Vector3, spread_degrees: float) -> Array[Vector3]:
	var count := _projectile_count()
	if count == 1:
		return [direction]

	var spread := deg_to_rad(spread_degrees)
	var directions: Array[Vector3] = []
	for i in count:
		var angle := lerpf(-spread, spread, float(i) / float(count - 1))
		directions.append(direction.rotated(Vector3.UP, angle))
	return directions


func _launch_projectile(scene: PackedScene, direction: Vector3, muzzle_distance: float) -> Node3D:
	var projectile := scene.instantiate() as Node3D
	_projectile_parent().add_child(projectile)
	projectile.global_position = global_position + direction * muzzle_distance
	return projectile


func _projectile_parent() -> Node:
	var current_scene := get_tree().current_scene
	return current_scene if current_scene != null else get_tree().root
