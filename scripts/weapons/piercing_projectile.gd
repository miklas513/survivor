extends Area3D

@export var speed: float = 20.0
@export var lifetime: float = 1.0
@export var spin_speed: float = 0.0

var damage: float = 1.0
var hits_left: int = 1
var poison_dps: float = 0.0
var poison_duration: float = 0.0

var _velocity: Vector3 = Vector3.ZERO


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func launch(direction: Vector3) -> void:
	_velocity = direction * speed
	look_at(global_position + direction, Vector3.UP)


func _physics_process(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
		return
	global_position += _velocity * delta
	rotate_object_local(Vector3.BACK, spin_speed * delta)


func _on_body_entered(body: Node3D) -> void:
	if hits_left <= 0 or not body.is_in_group("enemies"):
		return
	hits_left -= 1
	body.call("take_damage", damage)
	body.call("apply_poison", poison_dps, poison_duration)
	if hits_left <= 0:
		queue_free()
