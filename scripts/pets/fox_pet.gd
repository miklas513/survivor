extends Pet

const CRYSTAL_GROUP := &"xp_crystals"
const GRAB_DISTANCE := 0.5

var _rest_left: float = 0.0
var _crystal: MagnetPickup = null


func _act(delta: float) -> void:
	_rest_left -= delta
	if _rest_left <= 0.0 and not _is_reachable(_crystal):
		_crystal = _find_crystal()
	if _rest_left > 0.0 or _crystal == null:
		_follow_hero(delta)
		return
	_approach(_crystal.global_position, 0.0, delta)
	if _distance_between(global_position, _crystal.global_position) <= GRAB_DISTANCE:
		_grab()


func _grab() -> void:
	_crystal.collect()
	_crystal = null
	_rest_left = definition.get_interval(level)


func _find_crystal() -> MagnetPickup:
	var nearest: MagnetPickup = null
	var nearest_distance := INF
	for crystal: MagnetPickup in get_tree().get_nodes_in_group(CRYSTAL_GROUP):
		var distance := _distance_between(global_position, crystal.global_position)
		if distance < nearest_distance and _is_reachable(crystal):
			nearest = crystal
			nearest_distance = distance
	return nearest


func _is_reachable(crystal: Variant) -> bool:
	if not is_instance_valid(crystal) or crystal.is_queued_for_deletion():
		return false
	if crystal.is_drawn_to_hero():
		return false
	var distance := _distance_between(hero.global_position, crystal.global_position)
	return distance <= definition.get_reach(level)
