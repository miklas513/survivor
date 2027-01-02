extends CooldownWeapon

const SLASH_INNER_RATIO := 0.45

@export var slash_color: Color = Color(0.88, 0.95, 1.0, 0.9)
@export var arc_degrees: float = 130.0
@export var arc_degrees_per_level: float = 30.0
@export var reach_per_level: float = 0.2


func _attack() -> bool:
	var target := EnemyTargeting.find_nearest(self, _reach())
	if target == null:
		return false

	var direction := _horizontal_direction_to(target)
	if direction == Vector3.ZERO:
		direction = Vector3.FORWARD
	for enemy in EnemyTargeting.find_in_radius(get_tree(), global_position, _reach()):
		if _is_in_arc(enemy, direction):
			enemy.call("take_damage", _roll_damage())
	for breakable in Breakable.find_near(get_tree(), global_position, _reach()):
		if _is_in_arc(breakable, direction):
			breakable.take_hit()
	_show_slash(direction)
	return true


func _is_in_arc(enemy: Node3D, direction: Vector3) -> bool:
	var to_enemy := _horizontal_direction_to(enemy)
	if to_enemy == Vector3.ZERO:
		return true
	return rad_to_deg(direction.angle_to(to_enemy)) <= _arc_degrees() * 0.5


func _show_slash(direction: Vector3) -> void:
	var slash := WeaponEffects.sector(SLASH_INNER_RATIO, _arc_degrees(), slash_color)
	slash.basis = Basis.looking_at(direction).scaled(Vector3.ONE * _reach())
	slash.look = WeaponEffects.SLASH_MATERIAL
	slash.grow_from = 0.7
	slash.duration = 0.22
	add_child(slash)


func _arc_degrees() -> float:
	return arc_degrees + _level_bonus(arc_degrees_per_level)


func _reach() -> float:
	return _area(definition.attack_range + _level_bonus(reach_per_level))
