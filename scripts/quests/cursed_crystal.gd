extends Area3D
## Quest pickup: floats, spins and flies to the player before completing the crystal objective.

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
		_mesh.position.y = sin(_bob_time * 2.4) * 0.16
		_mesh.rotation.y += delta * 1.8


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
	if distance < 0.7:
		collect()
		return

	if distance < magnet_radius:
		_magnet_speed = minf(_magnet_speed + 20.0 * delta, 20.0)
		var target := Vector3(_player.global_position.x, global_position.y, _player.global_position.z)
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
