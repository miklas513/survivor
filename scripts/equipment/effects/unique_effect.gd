extends Node3D
class_name UniqueEffect

const DAMAGE_PER_LEVEL := 0.08
const FULL_CIRCLE := 360.0
const FLOOR_HEIGHT := 0.12

@onready var _hero := get_parent() as Node3D


func _scaled_damage(base_damage: float) -> float:
	var level_factor := 1.0 + DAMAGE_PER_LEVEL * float(RunManager.level - 1)
	return base_damage * level_factor * float(_hero.get("damage_mult"))


func _area(radius: float) -> float:
	return radius * float(_hero.get("area_mult"))


func _damage_around(radius: float, damage: float) -> void:
	for enemy in EnemyTargeting.find_in_radius(get_tree(), global_position, radius):
		enemy.call("take_damage", damage)


func _place_on_floor(effect: FadingEffect, place: Vector3) -> void:
	effect.position = Vector3(place.x, FLOOR_HEIGHT, place.z)
	_get_world().add_child(effect)


func _get_world() -> Node:
	return _hero.get_parent()
