extends RefCounted
class_name Obstacles

const WORLD_LAYER_MASK := 1
const CLEARANCE_RADIUS := 0.9
const CLEARANCE_HEIGHT := 1.0
const SEARCH_DIRECTIONS := 16


static func is_free(world: World3D, ground_position: Vector3) -> bool:
	var clearance := SphereShape3D.new()
	clearance.radius = CLEARANCE_RADIUS
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = clearance
	query.collision_mask = WORLD_LAYER_MASK
	query.transform.origin = Vector3(ground_position.x, CLEARANCE_HEIGHT, ground_position.z)
	return world.direct_space_state.intersect_shape(query, 1).is_empty()


static func find_free_offset(world: World3D, center: Vector3, offset: Vector3) -> Vector3:
	for i in SEARCH_DIRECTIONS:
		var candidate := offset.rotated(Vector3.UP, TAU * i / SEARCH_DIRECTIONS)
		if is_free(world, center + candidate):
			return candidate
	return offset
