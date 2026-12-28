extends Node3D
class_name Pet

const MIN_DIRECTION_LENGTH_SQUARED := 0.0001
const TURN_SPEED := 10.0
const APPROACH_RESPONSE := 5.0
const HERO_SPEED_LEAD := 1.35
const CATCH_UP_PER_METER := 0.35
const LEASH_DISTANCE := 22.0
const NEAREST_RETURN := 7.0
const FARTHEST_RETURN := 20.0
const RETURN_MARGIN := 1.0
const BREATHS_PER_SECOND := 0.7
const BREATH_DEPTH := 0.035
const LOOK_AROUND_SPEED := 0.6
const LOOK_AROUND_ANGLE := 0.35

@export var run_speed: float = 8.0
@export var follow_distance: float = 2.0
@export var flies: bool = false
@export var flap_speed: float = 2.4
@export var ring_color: Color = Color(1.0, 0.85, 0.5, 0.6)

var hero: Node3D = null
var definition: PetDefinition = null
var level: int = 1

var _idle_time: float = 0.0

@onready var _body: CreatureBody = $Body
@onready var _ring: MeshInstance3D = $Ring


func _ready() -> void:
	var ring_material := _ring.material_override.duplicate() as StandardMaterial3D
	ring_material.albedo_color = ring_color
	_ring.material_override = ring_material


func accompany(new_hero: Node3D, pet_definition: PetDefinition, pet_level: int) -> void:
	hero = new_hero
	definition = pet_definition
	level = pet_level
	position = new_hero.position + Vector3(follow_distance, 0.0, 0.0)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(hero):
		queue_free()
		return
	if _distance_between(global_position, hero.global_position) > LEASH_DISTANCE:
		_return_out_of_view()
	if flies:
		_body.walk(flap_speed * delta)
	_act(delta)


func _act(delta: float) -> void:
	_follow_hero(delta)


func _follow_hero(delta: float) -> void:
	_approach(hero.global_position, follow_distance, delta)


func _approach(destination: Vector3, stop_distance: float, delta: float) -> void:
	var offset := destination - global_position
	offset.y = 0.0
	var excess := offset.length() - stop_distance
	if excess <= 0.0 or offset.length_squared() < MIN_DIRECTION_LENGTH_SQUARED:
		_rest(delta)
		return
	_idle_time = 0.0
	var step := minf(excess * APPROACH_RESPONSE, _top_speed()) * delta
	global_position += offset.normalized() * step
	_turn_towards(offset, delta)
	_body.scale.y = 1.0
	_body.rotation.y = 0.0
	if not flies:
		_body.walk(step)


func _rest(delta: float) -> void:
	_idle_time += delta
	_body.scale.y = 1.0 + BREATH_DEPTH * sin(_idle_time * TAU * BREATHS_PER_SECOND)
	_body.rotation.y = LOOK_AROUND_ANGLE * sin(_idle_time * LOOK_AROUND_SPEED)
	if not flies:
		_body.stand_still(delta)


func _top_speed() -> float:
	var distance := _distance_between(global_position, hero.global_position)
	var hero_speed: Variant = hero.get("move_speed")
	var pace := run_speed
	if hero_speed is float:
		pace = maxf(run_speed, hero_speed * HERO_SPEED_LEAD)
	return pace * (1.0 + CATCH_UP_PER_METER * maxf(0.0, distance - definition.get_reach(level)))


func _turn_towards(direction: Vector3, delta: float) -> void:
	var yaw := atan2(direction.x, direction.z)
	rotation.y = lerp_angle(rotation.y, yaw, clampf(TURN_SPEED * delta, 0.0, 1.0))


func _distance_between(from: Vector3, to: Vector3) -> float:
	return Vector2(from.x, from.z).distance_to(Vector2(to.x, to.z))


func _return_out_of_view() -> void:
	var direction := global_position - hero.global_position
	direction.y = 0.0
	direction = direction.normalized()
	var distance := NEAREST_RETURN
	while distance < FARTHEST_RETURN and _is_in_view(hero.global_position + direction * distance):
		distance += RETURN_MARGIN
	global_position = hero.global_position + direction * distance
	global_position.y = 0.0


func _is_in_view(place: Vector3) -> bool:
	var camera := get_viewport().get_camera_3d()
	return camera != null and camera.is_position_in_frustum(place)
