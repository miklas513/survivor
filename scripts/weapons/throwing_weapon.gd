extends CooldownWeapon

const MUZZLE_DISTANCE := 0.5

@export var spread_degrees: float = 8.0
@export var pierced_enemies: int = 2
@export var poison_dps_ratio: float = 0.0
@export var poison_duration: float = 0.0
@export var heal_per_attack: float = 0.0
@export var chill_stacks: int = 0


func _attack() -> bool:
	var target := EnemyTargeting.find_nearest(self, definition.attack_range)
	if target == null:
		return false
	var direction := _horizontal_direction_to(target)
	if direction == Vector3.ZERO:
		return false

	for shot_direction in _fan_directions(direction, spread_degrees):
		var projectile := _launch_projectile(shot_direction, MUZZLE_DISTANCE)
		projectile.set("damage", _roll_damage())
		projectile.set("hits_left", pierced_enemies)
		projectile.set("poison_dps", _poison_dps(poison_dps_ratio))
		projectile.set("poison_duration", poison_duration)
		projectile.set("chill_stacks", chill_stacks)
		projectile.call("launch", shot_direction)
	if heal_per_attack > 0.0:
		_player.call("heal", heal_per_attack)
	return true
