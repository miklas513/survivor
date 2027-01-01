extends RefCounted
class_name TargetChoice

const HERO_NOTICE_DISTANCE := 5.0
const HERO_FORGET_DISTANCE := 8.0
const SECONDS_BETWEEN_CHOICES := 0.25

var _target: Node3D = null
var _until_choice: float = 0.0


func choose(walker: Node3D, hero: Node3D, delta: float) -> Node3D:
	_until_choice -= delta
	if _until_choice <= 0.0 or not EnemyTargeting.is_alive(_target):
		_until_choice = SECONDS_BETWEEN_CHOICES
		_target = _find_target(walker, hero)
	return _target


func _find_target(walker: Node3D, hero: Node3D) -> Node3D:
	var notice := HERO_FORGET_DISTANCE if _target == hero else HERO_NOTICE_DISTANCE
	if get_offset(walker, hero).length() <= notice:
		return hero
	var nearest := hero
	var nearest_distance := INF
	for target in get_living_targets(walker.get_tree()):
		var distance := get_offset(walker, target).length()
		if distance <= target.notice_distance and distance < nearest_distance:
			nearest_distance = distance
			nearest = target
	return nearest


static func get_living_targets(tree: SceneTree) -> Array[DefenceTarget]:
	var targets: Array[DefenceTarget] = []
	for target: DefenceTarget in tree.get_nodes_in_group(DefenceTarget.GROUP):
		if EnemyTargeting.is_alive(target):
			targets.append(target)
	return targets


static func get_offset(walker: Node3D, target: Node3D) -> Vector3:
	var offset := get_place(walker, target) - walker.global_position
	offset.y = 0.0
	return offset


static func get_place(walker: Node3D, target: Node3D) -> Vector3:
	if target is DefenceTarget:
		return (target as DefenceTarget).get_nearest_point(walker.global_position)
	return target.global_position
