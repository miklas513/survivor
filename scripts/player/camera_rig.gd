extends Node3D

const HERO_POSITION := &"hero_position"

@export var follow_speed: float = 8.0

var _target: Node3D = null


func _ready() -> void:
	_target = get_tree().get_first_node_in_group("player") as Node3D


func _process(delta: float) -> void:
	if not is_instance_valid(_target):
		_target = get_tree().get_first_node_in_group("player") as Node3D
		if _target == null:
			return

	var goal := Vector3(_target.global_position.x, global_position.y, _target.global_position.z)
	var weight := clampf(follow_speed * delta, 0.0, 1.0)
	global_position = global_position.lerp(goal, weight)
	RenderingServer.global_shader_parameter_set(HERO_POSITION, _target.global_position)


func jump_to_target() -> void:
	if is_instance_valid(_target):
		global_position.x = _target.global_position.x
		global_position.z = _target.global_position.z
