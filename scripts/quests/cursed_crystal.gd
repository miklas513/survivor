extends Area3D

const BOB_SPEED := 2.4
const BOB_HEIGHT := 0.16
const SPIN_SPEED := 1.8
const PICKUP_DISTANCE := 0.7
const MAGNET_ACCELERATION := 20.0
const MAX_MAGNET_SPEED := 20.0

@export var magnet_radius: float = 4.0

var _player: Node3D = null
var _bob_time: float = 0.0
var _magnet_speed: float = 0.0
var _collected: bool = false

@onready var _mesh: MeshInstance3D = $Mesh


func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player") as Node3D
	_bob_time = randf() * TAU


func _process(delta: float) -> void:
	_bob_time += delta
	if is_instance_valid(_mesh):
		_mesh.position.y = sin(_bob_time * BOB_SPEED) * BOB_HEIGHT
		_mesh.rotation.y += delta * SPIN_SPEED


func _physics_process(delta: float) -> void:
	if _collected:
		return
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
		if _player == null:
			return

	var to_player := _player.global_position - global_position
	to_player.y = 0.0
	var distance := to_player.length()
	if distance < PICKUP_DISTANCE:
		collect()
		return

	if distance < magnet_radius:
		_magnet_speed = minf(_magnet_speed + MAGNET_ACCELERATION * delta, MAX_MAGNET_SPEED)
		var target := Vector3(
			_player.global_position.x, global_position.y, _player.global_position.z
		)
		global_position = global_position.move_toward(target, _magnet_speed * delta)


func collect() -> void:
	if _collected:
		return
	_collected = true
	AudioManager.play_sfx(&"crystal_pickup", -5.0)
	QuestManager.register_crystal_collected()
	queue_free()


func is_collected() -> bool:
	return _collected
