extends PiercingProjectile

const CATCH_DISTANCE := 0.8

@export var outward_time: float = 0.55
@export var return_acceleration: float = 60.0

var _time_flying: float = 0.0
var _is_returning: bool = false

@onready var _thrower := get_tree().get_first_node_in_group("player") as Node3D


func _physics_process(delta: float) -> void:
	_time_flying += delta
	if not _is_returning and _time_flying >= outward_time:
		_turn_back()
	if _is_returning:
		speed += return_acceleration * delta
		_velocity = _direction_home() * speed
		if _distance_home() <= maxf(CATCH_DISTANCE, speed * delta):
			queue_free()
			return
	super(delta)


func _turn_back() -> void:
	_is_returning = true
	for body in get_overlapping_bodies():
		_on_body_entered(body)


func _direction_home() -> Vector3:
	return _offset_home().normalized()


func _distance_home() -> float:
	return _offset_home().length()


func _offset_home() -> Vector3:
	if not is_instance_valid(_thrower):
		return Vector3.ZERO
	var offset := _thrower.global_position - global_position
	offset.y = 0.0
	return offset
