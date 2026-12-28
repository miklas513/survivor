extends RefCounted
class_name EventPlace


static func find_near(hero: Node3D, distance_min: float, distance_max: float) -> Vector3:
	var direction := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU)
	var offset := direction * randf_range(distance_min, distance_max)
	var free_offset := Obstacles.find_free_offset(
		hero.get_world_3d(), hero.global_position, offset
	)
	var place := hero.global_position + free_offset
	return Vector3(place.x, 0.0, place.z)
