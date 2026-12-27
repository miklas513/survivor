extends AutoWeapon

const MAX_LEVEL := 5
const BASE_DAMAGE := 12.0
const DAMAGE_BONUS_PER_LEVEL := 0.15
const SPREAD_DEGREES := 7.0
const MUZZLE_DISTANCE := 0.6
const RETARGET_DELAY := 0.1

@export var base_interval: float = 0.9
@export var attack_range: float = 18.0
@export var bolt_scene: PackedScene

var _cooldown: float = 0.3


func _ready() -> void:
	if bolt_scene == null:
		bolt_scene = load("res://scenes/weapons/magic_bolt.tscn")


func _process(delta: float) -> void:
	if not RunManager.run_active:
		return

	_cooldown -= delta
	if _cooldown > 0.0:
		return

	var target := EnemyTargeting.find_nearest(self, attack_range)
	if target == null:
		_cooldown = RETARGET_DELAY
		return

	_fire_at(target)
	_cooldown = base_interval / _attack_speed_mult()


func upgrade_weapon() -> int:
	_weapon_level = mini(_weapon_level + 1, MAX_LEVEL)
	return _weapon_level


func _fire_at(target: Node3D) -> void:
	var direction := _horizontal_direction_to(target)
	if direction == Vector3.ZERO:
		return

	look_at(global_position + direction, Vector3.UP)
	for shot_direction in _fan_directions(direction, SPREAD_DEGREES):
		var bolt := _launch_projectile(bolt_scene, shot_direction, MUZZLE_DISTANCE)
		bolt.call("setup", shot_direction, _damage(), target)


func _damage() -> float:
	return BASE_DAMAGE * (1.0 + _level_bonus(DAMAGE_BONUS_PER_LEVEL)) * _damage_mult()
