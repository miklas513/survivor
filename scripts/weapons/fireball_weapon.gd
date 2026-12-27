extends AutoWeapon

const DAMAGE_BONUS_PER_LEVEL := 0.2
const SPREAD_DEGREES := 8.0
const MUZZLE_DISTANCE := 0.7
const RETARGET_DELAY := 0.2
const UNLOCK_DELAY := 0.25

@export var definition: WeaponDefinition
@export var blast_radius: float = 2.8
@export var blast_radius_per_level: float = 0.25
@export var burn_dps_ratio: float = 0.2
@export var burn_duration: float = 3.0

var _unlocked: bool = false
var _cooldown: float = 0.3


func _ready() -> void:
	if definition == null:
		definition = load("res://data/weapons/fireball.tres")
	set_process(_unlocked)


func unlock() -> void:
	_unlocked = true
	_cooldown = UNLOCK_DELAY
	set_process(true)


func is_unlocked() -> bool:
	return _unlocked


func upgrade_weapon() -> int:
	_weapon_level = mini(_weapon_level + 1, definition.max_level)
	unlock()
	return _weapon_level


func _process(delta: float) -> void:
	if not RunManager.run_active:
		return

	_cooldown -= delta
	if _cooldown > 0.0:
		return

	var target := EnemyTargeting.find_nearest(self, definition.attack_range)
	if target == null:
		_cooldown = RETARGET_DELAY
		return

	_fire_at(target)
	_cooldown = definition.base_interval / _attack_speed_mult()


func _fire_at(target: Node3D) -> void:
	var direction := _horizontal_direction_to(target)
	if direction == Vector3.ZERO:
		return

	for shot_direction in _fan_directions(direction, SPREAD_DEGREES):
		var fireball := _launch_projectile(
			definition.projectile_scene, shot_direction, MUZZLE_DISTANCE
		)
		fireball.call(
			"setup",
			shot_direction,
			_damage(),
			_blast_radius(),
			_damage() * burn_dps_ratio,
			burn_duration,
			target
		)


func _damage() -> float:
	return definition.base_damage * (1.0 + _level_bonus(DAMAGE_BONUS_PER_LEVEL)) * _damage_mult()


func _blast_radius() -> float:
	return blast_radius + _level_bonus(blast_radius_per_level)
