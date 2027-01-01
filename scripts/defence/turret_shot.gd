extends MeshInstance3D
class_name TurretShot

const SHOT_MATERIAL := preload("res://assets/materials/projectile.tres")
const BODY_HEIGHT := Vector3(0.0, 0.8, 0.0)
const SHORTEST_FLIGHT := 0.05

var _definition: TurretDefinition
var _damage: float
var _target: Node3D
var _start: Vector3
var _goal: Vector3
var _flight_seconds: float
var _flown: float = 0.0


func _init(definition: TurretDefinition, damage: float, target: Node3D) -> void:
	_definition = definition
	_damage = damage
	_target = target
	top_level = true
	mesh = definition.shot_model
	material_override = SHOT_MATERIAL
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _ready() -> void:
	global_position = (get_parent() as Node3D).to_global(position)
	scale = Vector3.ONE * _definition.shot_scale
	_start = global_position
	_goal = _target.global_position + BODY_HEIGHT
	_flight_seconds = maxf(SHORTEST_FLIGHT, _start.distance_to(_goal) / _definition.shot_speed)


func _physics_process(delta: float) -> void:
	_flown += delta
	if _is_homing() and EnemyTargeting.is_alive(_target):
		_goal = _target.global_position + BODY_HEIGHT
	var share := minf(1.0, _flown / _flight_seconds)
	_fly_to(_start.lerp(_goal, share) + Vector3.UP * sin(share * PI) * _definition.shot_arc)
	if share >= 1.0:
		_land()


func _is_homing() -> bool:
	return is_zero_approx(_definition.blast_radius)


func _fly_to(place: Vector3) -> void:
	if not place.is_equal_approx(global_position):
		look_at_from_position(global_position, place, _get_upright(place - global_position))
	scale = Vector3.ONE * _definition.shot_scale
	global_position = place


func _get_upright(way: Vector3) -> Vector3:
	return Vector3.RIGHT if way.cross(Vector3.UP).is_zero_approx() else Vector3.UP


func _land() -> void:
	for enemy in _find_victims():
		enemy.call("take_damage", _damage)
		if _definition.chill_stacks > 0 and EnemyTargeting.is_alive(enemy):
			enemy.call("apply_chill", _definition.chill_stacks)
	if not _is_homing():
		var blast := WeaponEffects.blast(_goal, _definition.blast_radius, _definition.blast_color)
		get_tree().root.add_child(blast)
	queue_free()


func _find_victims() -> Array[Node3D]:
	if not _is_homing():
		return EnemyTargeting.find_in_radius(get_tree(), _goal, _definition.blast_radius)
	var victims: Array[Node3D] = []
	if EnemyTargeting.is_alive(_target):
		victims.append(_target)
	return victims
