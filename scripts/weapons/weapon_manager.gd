extends CooldownWeapon

const SPREAD_DEGREES := 7.0
const MUZZLE_DISTANCE := 0.6


func _attack() -> bool:
	var target := EnemyTargeting.find_nearest(self, definition.attack_range)
	if target == null:
		return false
	var direction := _horizontal_direction_to(target)
	if direction == Vector3.ZERO:
		return false

	look_at(global_position + direction, Vector3.UP)
	for shot_direction in _fan_directions(direction, SPREAD_DEGREES):
		var bolt := _launch_projectile(shot_direction, MUZZLE_DISTANCE)
		bolt.call("setup", shot_direction, _roll_damage(), target)
	return true
