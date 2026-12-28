extends Node3D

const TURN_SPEED := 10.0
const MIN_DIRECTION_LENGTH_SQUARED := 0.0001
const FOLLOW_DISTANCE := 2.5
const DAMAGE_PER_LEVEL := 0.08

@export var move_speed: float = 6.5
@export var damage: float = 14.0
@export var strike_interval: float = 0.7
@export var strike_range: float = 1.4
@export var hunting_range: float = 12.0
@export var lifetime: float = 15.0

var master: Node3D = null

var _strike_cooldown: float = 0.0

@onready var _body: CreatureBody = $Body


func _physics_process(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0.0 or not is_instance_valid(master):
		queue_free()
		return

	_strike_cooldown = maxf(0.0, _strike_cooldown - delta)
	var prey := EnemyTargeting.find_nearest(master, hunting_range)
	if prey == null:
		_approach(master.global_position, FOLLOW_DISTANCE, delta)
		return
	_approach(prey.global_position, strike_range, delta)
	_try_strike()


func _approach(destination: Vector3, stop_distance: float, delta: float) -> void:
	var offset := destination - global_position
	offset.y = 0.0
	if offset.length_squared() > MIN_DIRECTION_LENGTH_SQUARED:
		var yaw := atan2(offset.x, offset.z)
		rotation.y = lerp_angle(rotation.y, yaw, clampf(TURN_SPEED * delta, 0.0, 1.0))
	if offset.length() <= stop_distance:
		_body.stand_still(delta)
		return
	global_position += offset.normalized() * move_speed * delta
	_body.walk(move_speed * delta)


func _try_strike() -> void:
	if _strike_cooldown > 0.0:
		return
	var victim := EnemyTargeting.find_nearest(self, strike_range)
	if victim == null:
		return
	_strike_cooldown = strike_interval
	victim.call("take_damage", _strike_damage())


func _strike_damage() -> float:
	var level_factor := 1.0 + DAMAGE_PER_LEVEL * float(RunManager.level - 1)
	return damage * level_factor * float(master.get("damage_mult"))
