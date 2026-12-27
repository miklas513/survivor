extends Area3D
## Magic bolt projectile with slight homing toward its target.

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
	if _velocity.length_squared() > 0.0001:
		look_at(global_position + _velocity, Vector3.UP)


func _physics_process(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
		return

	if is_instance_valid(_target):
		var target_alive: bool = true
		if _target.has_method("is_alive"):
			target_alive = bool(_target.call("is_alive"))
		if target_alive:
			var aim := _target.global_position + Vector3(0.0, 0.8, 0.0)
			var desired := aim - global_position
			if desired.length_squared() > 0.0001:
				var desired_velocity := desired.normalized() * speed
				_velocity = _velocity.lerp(desired_velocity, clampf(4.0 * delta, 0.0, 1.0))
				if _velocity.length_squared() > 0.0001:
					_velocity = _velocity.normalized() * speed

	global_position += _velocity * delta


func _on_body_entered(body: Node3D) -> void:
	if is_queued_for_deletion():
		return
	if body.is_in_group("enemies") and body.has_method("take_damage"):
		body.call("take_damage", damage)
		queue_free()
