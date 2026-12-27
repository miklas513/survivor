extends CooldownWeapon

@export var blast_radius: float = 2.4
@export var blast_radius_per_level: float = 0.2


func _attack() -> bool:
	var enemies := EnemyTargeting.find_in_radius(
		get_tree(), global_position, definition.attack_range
	)
	if enemies.is_empty():
		return false

	for index in _projectile_count():
		var meteor := definition.projectile_scene.instantiate() as Node3D
		meteor.set("damage", _roll_damage())
		meteor.set("blast_radius", blast_radius + _level_bonus(blast_radius_per_level))
		_projectile_parent().add_child(meteor)
		meteor.call("fall_on", enemies.pick_random().global_position)
	return true
