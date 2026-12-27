extends CooldownWeapon

const HIT_HEIGHT := Vector3(0.0, 0.9, 0.0)

@export var lightning_color: Color = Color(0.62, 0.86, 1.0)
@export var base_targets: int = 3
@export var jump_range: float = 5.0
@export var damage_kept_per_jump: float = 0.9


func _attack() -> bool:
	var target := EnemyTargeting.find_nearest(self, definition.attack_range)
	if target == null:
		return false

	var path := PackedVector3Array([global_position])
	var already_hit: Array[Node3D] = []
	var damage := _roll_damage()
	while target != null:
		path.append(target.global_position + HIT_HEIGHT)
		already_hit.append(target)
		var next := _next_target(target, already_hit)
		target.call("take_damage", damage)
		damage *= damage_kept_per_jump
		target = next
	_projectile_parent().add_child(WeaponEffects.lightning(path, lightning_color))
	return true


func _next_target(from: Node3D, already_hit: Array[Node3D]) -> Node3D:
	if already_hit.size() >= base_targets + _weapon_level - 1:
		return null
	var nearest: Node3D = null
	var nearest_distance := INF
	for enemy in EnemyTargeting.find_in_radius(get_tree(), from.global_position, jump_range):
		var distance := from.global_position.distance_squared_to(enemy.global_position)
		if distance < nearest_distance and enemy not in already_hit:
			nearest_distance = distance
			nearest = enemy
	return nearest
