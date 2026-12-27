extends RefCounted
class_name EnemyTargeting


static func is_alive(target: Variant) -> bool:
	if not is_instance_valid(target) or target.is_queued_for_deletion():
		return false
	return not target.has_method("is_alive") or bool(target.call("is_alive"))


static func get_living_enemies(tree: SceneTree) -> Array[Node3D]:
	var enemies: Array[Node3D] = []
	for node in tree.get_nodes_in_group("enemies"):
		if node is Node3D and is_alive(node):
			enemies.append(node)
	return enemies


static func find_in_radius(tree: SceneTree, center: Vector3, radius: float) -> Array[Node3D]:
	var enemies: Array[Node3D] = []
	for enemy in get_living_enemies(tree):
		var offset := enemy.global_position - center
		offset.y = 0.0
		if offset.length() <= radius:
			enemies.append(enemy)
	return enemies


static func find_nearest(origin: Node3D, max_distance: float) -> Node3D:
	var nearest: Node3D = null
	var nearest_distance := max_distance
	for enemy in get_living_enemies(origin.get_tree()):
		var distance := origin.global_position.distance_to(enemy.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = enemy
	return nearest
