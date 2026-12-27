extends Node3D
class_name AutoWeapon

const MIN_STAT_MULTIPLIER := 0.1
const CRITICAL_DAMAGE_MULTIPLIER := 2.0
const MIN_AIM_DISTANCE_SQUARED := 0.0001
const TWO_PROJECTILES_LEVEL := 3
const THREE_PROJECTILES_LEVEL := 5

@export var definition: WeaponDefinition
@export var extra_projectiles: int = 0

var _unlocked: bool = false
var _weapon_level: int = 1
var _ultra: UltraWeaponDefinition = null

@onready var _player := get_parent() as Node3D


func unlock() -> void:
	_unlocked = true


func is_unlocked() -> bool:
	return _unlocked


func upgrade_weapon() -> int:
	_weapon_level = mini(_weapon_level + 1, definition.max_level)
	return _weapon_level


func get_weapon_level() -> int:
	return _weapon_level


func evolve(ultra: UltraWeaponDefinition) -> void:
	_ultra = ultra
	for property: String in ultra.weapon_changes:
		if property not in self:
			push_error("AutoWeapon: %s has no '%s' for %s" % [name, property, ultra.id])
			continue
		set(property, ultra.weapon_changes[property])


func is_ultra() -> bool:
	return _ultra != null


func _level_bonus(bonus_per_level: float) -> float:
	return bonus_per_level * float(_weapon_level - 1)


func _damage() -> float:
	var level_mult := 1.0 + _level_bonus(definition.damage_bonus_per_level)
	var ultra_factor := _ultra.damage_factor if is_ultra() else 1.0
	return definition.base_damage * level_mult * ultra_factor * _player_multiplier(&"damage_mult")


func _roll_damage() -> float:
	var critical_chance: Variant = _player.get("critical_chance")
	if critical_chance is float and randf() < critical_chance:
		return _damage() * CRITICAL_DAMAGE_MULTIPLIER * _player_multiplier(&"critical_damage_mult")
	return _damage()


func _poison_dps(ratio: float) -> float:
	return _damage() * ratio * _player_multiplier(&"poison_mult")


func _attack_interval() -> float:
	return definition.base_interval / _player_multiplier(&"attack_speed_mult")


func _area(radius: float) -> float:
	return radius * _player_multiplier(&"area_mult")


func _player_multiplier(stat: StringName) -> float:
	var value: Variant = _player.get(stat)
	if value is float:
		return maxf(MIN_STAT_MULTIPLIER, value)
	return 1.0


func _projectile_count() -> int:
	if _weapon_level >= THREE_PROJECTILES_LEVEL:
		return 3 + extra_projectiles
	if _weapon_level >= TWO_PROJECTILES_LEVEL:
		return 2 + extra_projectiles
	return 1 + extra_projectiles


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


func _projectile_scene() -> PackedScene:
	if is_ultra() and _ultra.projectile_scene != null:
		return _ultra.projectile_scene
	return definition.projectile_scene


func _launch_projectile(direction: Vector3, muzzle_distance: float) -> Node3D:
	var projectile := _projectile_scene().instantiate() as Node3D
	_projectile_parent().add_child(projectile)
	projectile.global_position = global_position + direction * muzzle_distance
	return projectile


func _projectile_parent() -> Node:
	var current_scene := get_tree().current_scene
	return current_scene if current_scene != null else get_tree().root
