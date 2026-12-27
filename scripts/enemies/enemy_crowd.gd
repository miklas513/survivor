extends RefCounted
class_name EnemyCrowd

static var _positions: PackedVector3Array = PackedVector3Array()
static var _collected_frame: int = -1


static func get_positions(tree: SceneTree) -> PackedVector3Array:
	var frame := Engine.get_physics_frames()
	if frame != _collected_frame:
		_collected_frame = frame
		_positions = _collect(tree)
	return _positions


static func _collect(tree: SceneTree) -> PackedVector3Array:
	var positions := PackedVector3Array()
	for enemy: Node3D in tree.get_nodes_in_group("enemies"):
		positions.append(enemy.global_position)
	return positions
