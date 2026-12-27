extends Area3D

const HOMING_STRENGTH := 4.0
const TARGET_CENTER_OFFSET := Vector3(0.0, 0.8, 0.0)
const MIN_STEERING_LENGTH_SQUARED := 0.0001

@export var speed: float = 18.0
@export var damage: float = 12.0
@export var lifetime: float = 2.0

var _velocity: Vector3 = Vector3.ZERO
var _target: Node3D = null


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func setup(direction: Vector3, dmg: float, target: Node3D = null) -> void:
	damage = dmg
	_target = target
	_velocity = direction.normalized() * speed
	if _velocity.length_squared() > MIN_STEERING_LENGTH_SQUARED:
		look_at(global_position + _velocity, Vector3.UP)


func _physics_process(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
		return

	_steer_towards_target(delta)
	global_position += _velocity * delta


func _steer_towards_target(delta: float) -> void:
	if not EnemyTargeting.is_alive(_target):
		return
	var to_target := _target.global_position + TARGET_CENTER_OFFSET - global_position
	if to_target.length_squared() <= MIN_STEERING_LENGTH_SQUARED:
		return
	var desired_velocity := to_target.normalized() * speed
	_velocity = _velocity.lerp(desired_velocity, clampf(HOMING_STRENGTH * delta, 0.0, 1.0))
	if _velocity.length_squared() > MIN_STEERING_LENGTH_SQUARED:
		_velocity = _velocity.normalized() * speed


func _on_body_entered(body: Node3D) -> void:
	if is_queued_for_deletion():
		return
	if body.is_in_group("enemies") and body.has_method("take_damage"):
		body.call("take_damage", damage)
		queue_free()
