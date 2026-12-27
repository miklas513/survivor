extends RefCounted
class_name ObstacleSteering

const WORLD_LAYER := 1
const MAX_WALL_SLOPE := 0.5
const HEAD_ON_LENGTH := 0.05


static func around(walker: CharacterBody3D, direction: Vector3) -> Vector3:
	for i in walker.get_slide_collision_count():
		var collision := walker.get_slide_collision(i)
		var obstacle := collision.get_collider() as StaticBody3D
		if obstacle == null or not obstacle.get_collision_layer_value(WORLD_LAYER):
			continue
		var normal := collision.get_normal()
		if absf(normal.y) < MAX_WALL_SLOPE and direction.dot(normal) < 0.0:
			return _along_wall(direction, normal)
	return direction


static func _along_wall(direction: Vector3, normal: Vector3) -> Vector3:
	var flat_normal := Vector3(normal.x, 0.0, normal.z).normalized()
	var along := direction.slide(flat_normal)
	if along.length() < HEAD_ON_LENGTH:
		along = flat_normal.cross(Vector3.UP)
	return along.normalized() * direction.length()
