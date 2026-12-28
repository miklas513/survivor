extends MeshInstance3D
class_name CreatureBody

const FLASH_PARAMETER := &"flash"
const WALK_PHASE_PARAMETER := &"walk_phase"
const TINT_PARAMETER := &"tint"
const FROST_TINT := Color(0.35, 0.85, 1.9)
const SETTLE_RADIANS_PER_SECOND := 8.0

@export var stride_radians_per_meter: float = 3.2

var walk_phase: float = randf() * TAU

var _flashing: bool = false
var _frost: float = 0.0
var _own_tint: Color = Color.WHITE


func _ready() -> void:
	var scene_tint: Variant = get_instance_shader_parameter(TINT_PARAMETER)
	if scene_tint is Color:
		_own_tint = scene_tint
	set_instance_shader_parameter(WALK_PHASE_PARAMETER, walk_phase)


func is_flashing() -> bool:
	return _flashing


func start_flash() -> void:
	_flashing = true
	set_instance_shader_parameter(FLASH_PARAMETER, 1.0)


func stop_flash() -> void:
	_flashing = false
	set_instance_shader_parameter(FLASH_PARAMETER, 0.0)


func show_frost(strength: float) -> void:
	if is_equal_approx(strength, _frost):
		return
	_frost = strength
	set_instance_shader_parameter(TINT_PARAMETER, _own_tint.lerp(FROST_TINT, strength))


func walk(distance: float) -> void:
	_show_walk_phase(fposmod(walk_phase + distance * stride_radians_per_meter, TAU))


func stand_still(delta: float) -> void:
	var resting_phase := snappedf(walk_phase, PI)
	_show_walk_phase(move_toward(walk_phase, resting_phase, SETTLE_RADIANS_PER_SECOND * delta))


func _show_walk_phase(phase: float) -> void:
	walk_phase = phase
	set_instance_shader_parameter(WALK_PHASE_PARAMETER, walk_phase)
