extends Node3D

const TEST_SAVE_PATH := "user://test_endless_map_save.cfg"
const SETTLE_FRAMES := 3
const VIEW_RADIUS := 40.0
const RAY_HEIGHT := 5.0
const WORLD_LAYER_MASK := 1
const MIN_TREES_IN_VIEW := 5
const TREE_GROUP := "trees"
const COVER_GROUP := "ground_cover"
const MIN_COVER_IN_VIEW := 30
const DISTANT_POSITIONS: Array[Vector3] = [
	Vector3(35.0, 0.0, 0.0),
	Vector3(-75.0, 0.0, 130.0),
	Vector3(400.0, 0.0, -400.0),
	Vector3(-6000.0, 0.0, -6000.0),
]

var _failures: int = 0
var _game: Node3D = null


func _ready() -> void:
	_delete_test_save()
	SaveManager.save_path = TEST_SAVE_PATH
	SaveManager.reset_progress()
	_game = load("res://scenes/game/game.tscn").instantiate()
	add_child(_game)

	await _check_start_layout()
	for target in DISTANT_POSITIONS:
		await _check_map_around(target)

	_cleanup()
	if _failures == 0:
		print("TEST_ENDLESS_MAP OK positions=", DISTANT_POSITIONS.size())


func _check_start_layout() -> void:
	var before := _positions_in(TREE_GROUP)
	await _settle()
	_check(before == _positions_in(TREE_GROUP), "trees keep their layout at the start")


func _check_map_around(target: Vector3) -> void:
	_game.get_node("Player").global_position = target
	_game.get_node("CameraRig").global_position = target
	await _settle()

	for x: float in [-VIEW_RADIUS, 0.0, VIEW_RADIUS]:
		for z: float in [-VIEW_RADIUS, 0.0, VIEW_RADIUS]:
			var point := target + Vector3(x, 0.0, z)
			_check(_has_solid_ground(point), "solid ground at %s" % point)
			_check(_has_visible_ground(point), "visible ground at %s" % point)
	_check(_count_near(target, TREE_GROUP) >= MIN_TREES_IN_VIEW, "trees around %s" % target)
	_check(_count_near(target, COVER_GROUP) >= MIN_COVER_IN_VIEW, "plants around %s" % target)


func _settle() -> void:
	for i in SETTLE_FRAMES:
		await get_tree().process_frame
		await get_tree().physics_frame


func _has_solid_ground(point: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(
		point + Vector3.UP * RAY_HEIGHT, point + Vector3.DOWN * RAY_HEIGHT, WORLD_LAYER_MASK
	)
	return not get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _has_visible_ground(point: Vector3) -> bool:
	var mesh := _game.find_child("Ground").get_node("MeshInstance3D") as MeshInstance3D
	var bounds := mesh.global_transform * mesh.get_aabb()
	var area := Rect2(bounds.position.x, bounds.position.z, bounds.size.x, bounds.size.z)
	return area.has_point(Vector2(point.x, point.z))


func _positions_in(group: StringName) -> Array[Vector3]:
	var positions: Array[Vector3] = []
	for prop: Node3D in get_tree().get_nodes_in_group(group):
		positions.append(prop.global_position)
	return positions


func _count_near(target: Vector3, group: StringName) -> int:
	var count := 0
	for prop_position in _positions_in(group):
		if prop_position.distance_to(target) <= VIEW_RADIUS:
			count += 1
	return count


func _check(condition: bool, label: String) -> void:
	if condition:
		return
	_failures += 1
	push_error("TEST_ENDLESS_MAP FAILED: " + label)


func _cleanup() -> void:
	_game.queue_free()
	RunManager.abort_run()
	SaveManager.save_path = SaveManager.DEFAULT_SAVE_PATH
	SaveManager.load_game()
	_delete_test_save()


func _delete_test_save() -> void:
	if FileAccess.file_exists(TEST_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH))
