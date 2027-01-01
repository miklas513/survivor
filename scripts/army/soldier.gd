extends DefenceTarget
class_name Soldier

const SOLDIER_GROUP := &"soldiers"
const SECONDS_BETWEEN_LOOKS := 0.25
const POST_TOLERANCE := 0.25
const APPROACH_SHARE := 0.8
const TURN_SPEED := 10.0
const MIN_STEP := 0.001
const ELBOW_ROOM := 0.9
const ROOM_AROUND_TURRETS := 1.6
const MUZZLE := Vector3(0.0, 1.1, 0.0)
const TOWARDS_THE_FIELD := Vector3.BACK
const LUNGE := Vector3(0.0, 0.0, 0.35)
const LUNGE_SECONDS := 0.08
const RECOVERY_SECONDS := 0.2
const LYING_ANGLE := -PI / 2.0
const FALL_SECONDS := 0.35
const HEALTH_SHARE_PARAMETER := &"share"

var _troop: TroopDefinition
var _level: int
var _post: Vector3
var _prey: Node3D = null
var _until_look: float = randf() * SECONDS_BETWEEN_LOOKS
var _until_strike: float = 0.0
var _motion: Tween = null

@onready var _body: CreatureBody = $Body
@onready var _ring: Node3D = $Ring
@onready var _health_bar: MeshInstance3D = $HealthBar


func _ready() -> void:
	super()
	add_to_group(SOLDIER_GROUP)
	health_changed.connect(_show_health)
	fallen.connect(_lie_down)
	_face_the_field()
	_show_health(health, max_health)


func enlist(troop: TroopDefinition, level: int, post: Vector3) -> void:
	_troop = troop
	_level = level
	_post = post
	max_health = troop.get_health(level)
	position = post


func restore() -> void:
	if not is_alive():
		global_position = _post
		_stand_up()
	super()


func _physics_process(delta: float) -> void:
	if not is_alive() or not RunManager.run_active:
		return
	_until_strike -= delta
	_look_around(delta)
	if _prey == null:
		_return_to_post(delta)
		return
	_walk_to(_prey.global_position, _troop.reach * APPROACH_SHARE, delta)
	_turn_towards(_prey.global_position - global_position, delta)
	_try_strike()


func _look_around(delta: float) -> void:
	_until_look -= delta
	if not EnemyTargeting.is_alive(_prey):
		_prey = null
	if _until_look > 0.0:
		return
	_until_look = SECONDS_BETWEEN_LOOKS
	_prey = _find_prey()


func _find_prey() -> Node3D:
	var nearest: Node3D = null
	var nearest_distance := INF
	for enemy in EnemyTargeting.find_in_radius(get_tree(), _post, _troop.guard_distance):
		var distance := _get_way(enemy.global_position).length()
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = enemy
	return nearest


func _return_to_post(delta: float) -> void:
	_walk_to(_post, POST_TOLERANCE, delta)
	var way := _get_way(_post)
	_turn_towards(way if way.length() > POST_TOLERANCE else TOWARDS_THE_FIELD, delta)


func _walk_to(goal: Vector3, stop_distance: float, delta: float) -> void:
	var way := _get_way(goal)
	var direction := way.normalized() if way.length() > stop_distance else Vector3.ZERO
	var course := _steer_around_turrets(direction + _get_push_of_comrades())
	var step := course.limit_length() * _troop.move_speed * delta
	if step.length() < MIN_STEP:
		_body.stand_still(delta)
		return
	global_position += step
	_body.walk(step.length())


func _get_push_of_comrades() -> Vector3:
	var push := Vector3.ZERO
	for comrade: Soldier in get_tree().get_nodes_in_group(SOLDIER_GROUP):
		var offset := -_get_way(comrade.global_position)
		var distance := offset.length()
		if distance > MIN_STEP and distance < ELBOW_ROOM:
			push += offset / distance * (1.0 - distance / ELBOW_ROOM)
	return push


func _steer_around_turrets(course: Vector3) -> Vector3:
	for site: Node3D in get_tree().get_nodes_in_group(TurretSite.GROUP):
		var offset := -_get_way(site.global_position)
		if offset.length() < ROOM_AROUND_TURRETS and course.dot(offset) < 0.0:
			return ObstacleSteering.along_wall(course, offset)
	return course


func _get_way(goal: Vector3) -> Vector3:
	var way := goal - global_position
	way.y = 0.0
	return way


func _turn_towards(direction: Vector3, delta: float) -> void:
	var yaw := atan2(direction.x, direction.z)
	rotation.y = lerp_angle(rotation.y, yaw, minf(1.0, delta * TURN_SPEED))


func _try_strike() -> void:
	if _until_strike > 0.0 or _get_way(_prey.global_position).length() > _troop.reach:
		return
	_until_strike = _troop.seconds_per_strike
	_lunge()
	if _troop.shot == null:
		_prey.call("take_damage", _troop.get_damage(_level))
		return
	var shot := DefenceShot.new(_troop.shot, _troop.get_damage(_level), _prey)
	shot.position = MUZZLE
	add_child(shot)


func _lunge() -> void:
	_start_motion()
	_motion.tween_property(_body, "position", LUNGE, LUNGE_SECONDS)
	_motion.tween_property(_body, "position", Vector3.ZERO, RECOVERY_SECONDS)


func _lie_down() -> void:
	remove_from_group(SOLDIER_GROUP)
	_prey = null
	_ring.hide()
	_start_motion()
	_motion.tween_property(_body, "rotation:x", LYING_ANGLE, FALL_SECONDS)


func _stand_up() -> void:
	add_to_group(SOLDIER_GROUP)
	_stop_motion()
	_body.position = Vector3.ZERO
	_body.rotation.x = 0.0
	_ring.show()
	_face_the_field()


func _start_motion() -> void:
	_stop_motion()
	_motion = create_tween().set_trans(Tween.TRANS_SINE)


func _stop_motion() -> void:
	if _motion != null:
		_motion.kill()


func _face_the_field() -> void:
	rotation.y = atan2(TOWARDS_THE_FIELD.x, TOWARDS_THE_FIELD.z)


func _show_health(current: float, maximum: float) -> void:
	_health_bar.visible = is_alive()
	_health_bar.set_instance_shader_parameter(HEALTH_SHARE_PARAMETER, current / maximum)
