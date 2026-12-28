extends Area3D
class_name MagnetPickup

const MIN_MAGNET_MULTIPLIER := 0.1

@export var magnet_radius: float = 3.5
@export var pickup_distance: float = 0.6
@export var magnet_acceleration: float = 24.0
@export var max_magnet_speed: float = 24.0
@export var bob_speed: float = 3.0
@export var bob_height: float = 0.12
@export var spin_speed: float = 2.5

var _player: Node3D = null
var _bob_time: float = 0.0
var _magnet_speed: float = 0.0

@onready var _mesh: MeshInstance3D = $Mesh


func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player") as Node3D
	_bob_time = randf() * TAU


func _process(delta: float) -> void:
	_bob_time += delta
	_mesh.position.y = sin(_bob_time * bob_speed) * bob_height
	_mesh.rotation.y += delta * spin_speed


func _physics_process(delta: float) -> void:
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
	if _player == null or is_queued_for_deletion() or not _is_wanted():
		return

	var to_player := _player.global_position - global_position
	to_player.y = 0.0
	var distance := to_player.length()
	if distance < pickup_distance:
		collect()
	elif distance < _current_magnet_radius():
		_fly_to_player(delta)


func is_drawn_to_hero() -> bool:
	if not is_instance_valid(_player):
		return false
	var offset := _player.global_position - global_position
	offset.y = 0.0
	return offset.length() < _current_magnet_radius()


func collect() -> void:
	push_error("MagnetPickup: %s does not implement collect()" % name)


func _is_wanted() -> bool:
	return true


func _current_magnet_radius() -> float:
	return magnet_radius


func _magnet_radius_with_upgrades() -> float:
	var multiplier: Variant = _player.get("pickup_radius_mult")
	if multiplier is float:
		return magnet_radius * maxf(MIN_MAGNET_MULTIPLIER, multiplier)
	return magnet_radius


func _fly_to_player(delta: float) -> void:
	_magnet_speed = minf(_magnet_speed + magnet_acceleration * delta, max_magnet_speed)
	var target := Vector3(_player.global_position.x, global_position.y, _player.global_position.z)
	global_position = global_position.move_toward(target, _magnet_speed * delta)
