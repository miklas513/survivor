extends MeshInstance3D
class_name CreatureBody

const FLASH_PARAMETER := &"flash"
const WALK_PHASE_PARAMETER := &"walk_phase"
const TINT_PARAMETER := &"tint"
const BARE_HEAD_PARAMETER := &"bare_head"
const FROST_TINT := Color(0.35, 0.85, 1.9)
const SETTLE_RADIANS_PER_SECOND := 8.0
const MIRROR_PARAMETER := &"mirror"
const AWAY_PARAMETER := &"away"
const STANDING_PARAMETER := &"standing"
const SWING_PARAMETER := &"swing"
const DASHING_PARAMETER := &"dashing"
const SWING_SECONDS := 0.32
const NO_SWING := -1.0
const CLEARLY_SIDEWAYS := 0.22
const CLEARLY_AWAY := -0.55
const CLEARLY_TOWARDS := -0.35

@export var stride_radians_per_meter: float = 3.2

var walk_phase: float = randf() * TAU

var _flashing: bool = false
var _frost: float = 0.0
var _own_tint: Color = Color.WHITE
var _gear: MeshInstance3D = null
var _mirror: float = 1.0
var _away: float = 0.0
var _standing: float = 0.0
var _dashing: float = 0.0
var _swing: Tween = null


func _ready() -> void:
	var scene_tint: Variant = get_instance_shader_parameter(TINT_PARAMETER)
	if scene_tint is Color:
		_own_tint = scene_tint
	_show(WALK_PHASE_PARAMETER, walk_phase)
	set_notify_transform(true)
	_look_around()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED:
		_look_around()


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
	_stand(0.0)
	_show_walk_phase(fposmod(walk_phase + distance * stride_radians_per_meter, TAU))


func stand_still(delta: float) -> void:
	_stand(1.0)
	var resting_phase := snappedf(walk_phase, PI)
	_show_walk_phase(move_toward(walk_phase, resting_phase, SETTLE_RADIANS_PER_SECOND * delta))


func _stand(standing: float) -> void:
	if standing != _standing:
		_standing = standing
		_show(STANDING_PARAMETER, standing)


func _look_around() -> void:
	var ahead := global_basis.z.normalized()
	var mirror := _mirror if absf(ahead.x) < CLEARLY_SIDEWAYS else signf(ahead.x)
	if mirror != _mirror:
		_mirror = mirror
		_show(MIRROR_PARAMETER, mirror)
	var away := _away
	if ahead.z < CLEARLY_AWAY:
		away = 1.0
	elif ahead.z > CLEARLY_TOWARDS:
		away = 0.0
	if away != _away:
		_away = away
		_show(AWAY_PARAMETER, away)


func show_dash(is_dashing: bool) -> void:
	var dashing := 1.0 if is_dashing else 0.0
	if dashing != _dashing:
		_dashing = dashing
		_show(DASHING_PARAMETER, dashing)


func swing() -> void:
	if _swing != null:
		_swing.kill()
	_swing = create_tween()
	_swing.tween_method(_show_swing, 0.0, 1.0, SWING_SECONDS)
	_swing.tween_callback(_show_swing.bind(NO_SWING))


func _show_swing(share: float) -> void:
	_show(SWING_PARAMETER, share)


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
	for parameter: StringName in [
		FLASH_PARAMETER,
		WALK_PHASE_PARAMETER,
		TINT_PARAMETER,
		MIRROR_PARAMETER,
		AWAY_PARAMETER,
		STANDING_PARAMETER
	]:
		var value: Variant = get_instance_shader_parameter(parameter)
		if value != null:
			_gear.set_instance_shader_parameter(parameter, value)


func get_gear() -> MeshInstance3D:
	return _gear


func _show(parameter: StringName, value: Variant) -> void:
	set_instance_shader_parameter(parameter, value)
	if _gear != null:
		_gear.set_instance_shader_parameter(parameter, value)
