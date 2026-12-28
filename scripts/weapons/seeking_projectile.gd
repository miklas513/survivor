extends PiercingProjectile

const TURN_STRENGTH := 9.0
const MIN_STEERING_LENGTH_SQUARED := 0.0001

@export var seek_range: float = 9.0

var _target: Node3D = null
var _already_hit: Array[Node3D] = []


func _physics_process(delta: float) -> void:
	if not EnemyTargeting.is_alive(_target):
		_target = _find_next_target()
	if _target != null:
		_steer(delta)
	super(delta)


func _on_body_entered(body: Node3D) -> void:
	if body in _already_hit:
		return
	_already_hit.append(body)
	if body == _target:
		_target = null
	super(body)


func _find_next_target() -> Node3D:
	var nearest: Node3D = null
	var nearest_distance := INF
	for enemy in EnemyTargeting.find_in_radius(get_tree(), global_position, seek_range):
		var distance := global_position.distance_squared_to(enemy.global_position)
		if distance < nearest_distance and enemy not in _already_hit:
			nearest_distance = distance
			nearest = enemy
	return nearest


func _steer(delta: float) -> void:
	var offset := _target.global_position - global_position
	offset.y = 0.0
	if offset.length_squared() < MIN_STEERING_LENGTH_SQUARED:
		return
	var wanted := offset.normalized() * speed
	_velocity = _velocity.lerp(wanted, clampf(TURN_STRENGTH * delta, 0.0, 1.0))
	if _velocity.length_squared() > MIN_STEERING_LENGTH_SQUARED:
		look_at(global_position + _velocity, Vector3.UP)
