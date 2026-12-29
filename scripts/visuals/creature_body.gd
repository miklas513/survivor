extends MeshInstance3D
class_name CreatureBody

const FLASH_PARAMETER := &"flash"
const WALK_PHASE_PARAMETER := &"walk_phase"
const TINT_PARAMETER := &"tint"
const BARE_HEAD_PARAMETER := &"bare_head"
const FROST_TINT := Color(0.35, 0.85, 1.9)
const SETTLE_RADIANS_PER_SECOND := 8.0

@export var stride_radians_per_meter: float = 3.2

var walk_phase: float = randf() * TAU

var _flashing: bool = false
var _frost: float = 0.0
var _own_tint: Color = Color.WHITE
var _gear: MeshInstance3D = null


func _ready() -> void:
	var scene_tint: Variant = get_instance_shader_parameter(TINT_PARAMETER)
	if scene_tint is Color:
		_own_tint = scene_tint
	_show(WALK_PHASE_PARAMETER, walk_phase)


func is_flashing() -> bool:
	return _flashing


func start_flash() -> void:
	_flashing = true
	_show(FLASH_PARAMETER, 1.0)


func fade_flash(strength: float) -> void:
	_show(FLASH_PARAMETER, strength)


func stop_flash() -> void:
	_flashing = false
	_show(FLASH_PARAMETER, 0.0)


func show_frost(strength: float) -> void:
	if is_equal_approx(strength, _frost):
		return
	_frost = strength
	_show(TINT_PARAMETER, _own_tint.lerp(FROST_TINT, strength))


func walk(distance: float) -> void:
	_show_walk_phase(fposmod(walk_phase + distance * stride_radians_per_meter, TAU))


func stand_still(delta: float) -> void:
	var resting_phase := snappedf(walk_phase, PI)
	_show_walk_phase(move_toward(walk_phase, resting_phase, SETTLE_RADIANS_PER_SECOND * delta))


func _show_walk_phase(phase: float) -> void:
	walk_phase = phase
	_show(WALK_PHASE_PARAMETER, walk_phase)


func wear(gear: Mesh) -> void:
	if _gear == null:
		_gear = MeshInstance3D.new()
		_gear.material_override = material_override
		_gear.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_gear)
	_gear.mesh = gear
	var covers_head: bool = gear != null and gear.has_meta(HeroOutfit.COVERS_HEAD)
	set_instance_shader_parameter(BARE_HEAD_PARAMETER, 1.0 if covers_head else 0.0)
	for parameter: StringName in [FLASH_PARAMETER, WALK_PHASE_PARAMETER, TINT_PARAMETER]:
		var value: Variant = get_instance_shader_parameter(parameter)
		if value != null:
			_gear.set_instance_shader_parameter(parameter, value)


func get_gear() -> MeshInstance3D:
	return _gear


func _show(parameter: StringName, value: Variant) -> void:
	set_instance_shader_parameter(parameter, value)
	if _gear != null:
		_gear.set_instance_shader_parameter(parameter, value)
