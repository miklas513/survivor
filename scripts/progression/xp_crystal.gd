extends Area3D
## XP crystal pickup: bobs, spins and flies to the player inside the magnet radius.

@export var value: int = 1
@export var base_magnet_radius: float = 3.5
@export var lifetime: float = 60.0

const RARE_COLOR := Color(1.0, 0.75, 0.2)

var is_rare: bool = false

var _player: Node3D = null
var _bob_time: float = 0.0
var _magnet_speed: float = 0.0

@onready var _mesh: MeshInstance3D = $Mesh


func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player") as Node3D
	_bob_time = randf() * TAU


## Marks the crystal as a rare drop: larger and golden.
func make_rare() -> void:
	is_rare = true
	_mesh.scale = Vector3.ONE * 1.5
	var material := _mesh.get_active_material(0).duplicate() as StandardMaterial3D
	material.albedo_color = RARE_COLOR
	material.emission = RARE_COLOR
	_mesh.material_override = material


func _process(delta: float) -> void:
	_bob_time += delta
	if is_instance_valid(_mesh):
		_mesh.position.y = sin(_bob_time * 3.0) * 0.12
		_mesh.rotation.y += delta * 2.5


func _physics_process(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
		return

	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
		if _player == null:
			return

	var radius := base_magnet_radius
	var mult: Variant = _player.get("pickup_radius_mult")
	if mult is float:
		radius *= maxf(0.1, mult)

	var to_player := _player.global_position - global_position
	to_player.y = 0.0
	var distance := to_player.length()

	if distance < 0.6:
		AudioManager.play_sfx(&"xp_pickup", -8.0, 0.06)
		RunManager.add_xp(float(value))
		queue_free()
		return

	if distance < radius:
		_magnet_speed = minf(_magnet_speed + 24.0 * delta, 24.0)
		var target := Vector3(_player.global_position.x, global_position.y, _player.global_position.z)
		global_position = global_position.move_toward(target, _magnet_speed * delta)
