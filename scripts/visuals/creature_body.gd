extends MeshInstance3D
class_name CreatureBody

const FLASH_PARAMETER := &"flash"
const WALK_PHASE_PARAMETER := &"walk_phase"

@export var stride_radians_per_meter: float = 3.2

var walk_phase: float = randf() * TAU

var _flashing: bool = false


func _ready() -> void:
	set_instance_shader_parameter(WALK_PHASE_PARAMETER, walk_phase)


func is_flashing() -> bool:
	return _flashing


func start_flash() -> void:
	_flashing = true
	set_instance_shader_parameter(FLASH_PARAMETER, 1.0)


func stop_flash() -> void:
	_flashing = false
	set_instance_shader_parameter(FLASH_PARAMETER, 0.0)


func walk(distance: float) -> void:
	walk_phase = fposmod(walk_phase + distance * stride_radians_per_meter, TAU)
	set_instance_shader_parameter(WALK_PHASE_PARAMETER, walk_phase)
