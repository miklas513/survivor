extends Node
class_name AttackMotion

enum Kind { BLOW, CHARGE, CAST }

const STRIKE_PARAMETER := &"strike"
const KIND_PARAMETER := &"strike_kind"
const STRIKE_PATH := "instance_shader_parameters/strike"
const KINDS: Dictionary[StringName, Kind] = {
	&"spikes": Kind.BLOW,
	&"shards": Kind.BLOW,
	&"nova": Kind.BLOW,
	&"charge": Kind.CHARGE,
	&"summon": Kind.CAST,
	&"rain": Kind.CAST,
	&"rage": Kind.CAST,
}
const REARED_BACK := -1.0
const THRUST_FORWARD := 1.0
const REST := 0.0
const READY_SHARE := 0.6
const CALM_SECONDS := 0.06
const THRUST_SECONDS := 0.12
const HOLD_SECONDS := 0.10
const SETTLE_SECONDS := 0.40
const REACH_MARGIN := 2.5

@export var body: MeshInstance3D

var _motion: Tween = null


func _ready() -> void:
	if body == null:
		push_error("AttackMotion: %s has no body to move" % get_parent().name)
		return
	body.extra_cull_margin = REACH_MARGIN
	_show_strike(REST)
	_show_kind(Kind.BLOW)
	get_parent().connect("attack_telegraphed", _rear_back)
	get_parent().connect("attack_started", _finish_thrust)


func _rear_back(kind: StringName, delay: float) -> void:
	_start_motion()
	var spare := delay - THRUST_SECONDS
	if not is_zero_approx(_get_strike()):
		_motion.tween_property(body, STRIKE_PATH, REST, CALM_SECONDS)
		spare -= CALM_SECONDS
	_motion.tween_callback(_show_kind.bind(KINDS.get(kind, Kind.BLOW)))
	var rise := maxf(spare * READY_SHARE, 0.0)
	_motion.tween_property(body, STRIKE_PATH, REARED_BACK, rise).set_ease(Tween.EASE_IN_OUT)
	_motion.tween_interval(maxf(spare - rise, 0.0))
	_motion.tween_property(body, STRIKE_PATH, THRUST_FORWARD, THRUST_SECONDS).set_ease(
		Tween.EASE_IN
	)
	_settle_after(HOLD_SECONDS)


func _finish_thrust(kind: StringName) -> void:
	_start_motion()
	_show_kind(KINDS.get(kind, Kind.BLOW))
	_show_strike(THRUST_FORWARD)
	_settle_after(_get_hold_seconds(kind))


func _settle_after(seconds: float) -> void:
	_motion.tween_interval(seconds)
	_motion.tween_property(body, STRIKE_PATH, REST, SETTLE_SECONDS).set_ease(Tween.EASE_IN_OUT)


func _get_hold_seconds(kind: StringName) -> float:
	if KINDS.get(kind, Kind.BLOW) == Kind.CHARGE:
		return get_parent().get("charge_duration")
	return HOLD_SECONDS


func _start_motion() -> void:
	if _motion != null:
		_motion.kill()
	_motion = create_tween().set_trans(Tween.TRANS_SINE)


func _get_strike() -> float:
	return body.get_instance_shader_parameter(STRIKE_PARAMETER)


func _show_strike(strike: float) -> void:
	body.set_instance_shader_parameter(STRIKE_PARAMETER, strike)


func _show_kind(kind: Kind) -> void:
	body.set_instance_shader_parameter(KIND_PARAMETER, kind)
