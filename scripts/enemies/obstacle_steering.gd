extends RefCounted
class_name ObstacleSteering

const WORLD_LAYER := 1
const MAX_WALL_SLOPE := 0.5
const HEAD_ON_LENGTH := 0.05
const WALL_END_FACING := 0.98
const DETOUR_SECONDS := 0.25

var _detour: Vector3 = Vector3.ZERO
var _detour_left: float = 0.0


func steer(walker: CharacterBody3D, direction: Vector3, delta: float) -> Vector3:
	_detour_left -= delta
	var collision := _find_blocking_collision(walker, direction)
	if collision != null and _is_behind_long_wall(walker, direction, collision):
		_detour = _around_long_wall(walker, collision)
		_detour_left = DETOUR_SECONDS
	if _detour_left > 0.0:
		return _detour * direction.length()
	return around(walker, direction)


static func around(walker: CharacterBody3D, direction: Vector3) -> Vector3:
	var collision := _find_blocking_collision(walker, direction)
	if collision == null:
		return direction
	return _along_wall(direction, collision.get_normal())


static func _find_blocking_collision(
	walker: CharacterBody3D, direction: Vector3
) -> KinematicCollision3D:
	for i in walker.get_slide_collision_count():
		var collision := walker.get_slide_collision(i)
		var obstacle := collision.get_collider() as StaticBody3D
		if obstacle == null or not obstacle.get_collision_layer_value(WORLD_LAYER):
			continue
		var normal := collision.get_normal()
		if absf(normal.y) < MAX_WALL_SLOPE and direction.dot(normal) < 0.0:
			return collision
	return null


static func _is_behind_long_wall(
	walker: Node3D, direction: Vector3, collision: KinematicCollision3D
) -> bool:
	var shape_node := collision.get_collider_shape() as CollisionShape3D
	if shape_node == null or not shape_node.shape is BoxShape3D:
		return false
	var long_axis := shape_node.global_basis.x.normalized()
	if absf(long_axis.dot(collision.get_normal())) > WALL_END_FACING:
		return false
	var side := shape_node.to_local(walker.global_position).z
	return side * direction.dot(shape_node.global_basis.z) < 0.0


static func _around_long_wall(walker: Node3D, collision: KinematicCollision3D) -> Vector3:
	var wall := collision.get_collider() as Node3D
	var place := wall.to_local(walker.global_position)
	var to_nearest_end := wall.global_basis.x.normalized() * (-1.0 if place.x < 0.0 else 1.0)
	var to_other_side := wall.global_basis.z.normalized() * (1.0 if place.z < 0.0 else -1.0)
	var along := _flat(collision.get_normal()).cross(Vector3.UP)
	return along if along.dot(to_nearest_end + to_other_side) > 0.0 else -along


static func _along_wall(direction: Vector3, normal: Vector3) -> Vector3:
	var flat_normal := _flat(normal)
	var along := direction.slide(flat_normal)
	if along.length() < HEAD_ON_LENGTH:
		along = flat_normal.cross(Vector3.UP)
	return along.normalized() * direction.length()


static func _flat(normal: Vector3) -> Vector3:
	return Vector3(normal.x, 0.0, normal.z).normalized()
