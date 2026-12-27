extends CooldownWeapon

const SPREAD_DEGREES := 8.0
const MUZZLE_DISTANCE := 0.7

@export var blast_radius: float = 2.8
@export var blast_radius_per_level: float = 0.25
@export var burn_dps_ratio: float = 0.2
@export var burn_duration: float = 3.0


func _attack() -> bool:
	var target := EnemyTargeting.find_nearest(self, definition.attack_range)
	if target == null:
		return false
	var direction := _horizontal_direction_to(target)
	if direction == Vector3.ZERO:
		return false

	for shot_direction in _fan_directions(direction, SPREAD_DEGREES):
		var fireball := _launch_projectile(shot_direction, MUZZLE_DISTANCE)
		fireball.call(
			"setup",
			shot_direction,
			_roll_damage(),
			_blast_radius(),
			_damage() * burn_dps_ratio,
			burn_duration,
			target
		)
	return true


func _blast_radius() -> float:
	return _area(blast_radius + _level_bonus(blast_radius_per_level))
