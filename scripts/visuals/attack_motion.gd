extends Node
class_name AttackMotion

const STRIKE_PARAMETER := &"strike"
const STRIKE_PATH := "instance_shader_parameters/strike"
const REARED_BACK := -1.0
const THRUST_FORWARD := 1.0
const READY_SHARE := 0.7
const THRUST_SECONDS := 0.10
const SETTLE_SECONDS := 0.42

@export var body: MeshInstance3D

var _motion: Tween = null


func _ready() -> void:
	if body == null:
		push_error("AttackMotion: %s has no body to move" % get_parent().name)
		return
	body.set_instance_shader_parameter(STRIKE_PARAMETER, 0.0)
	get_parent().connect("attack_telegraphed", _rear_back)
	get_parent().connect("attack_started", _thrust)


func _rear_back(_kind: StringName, delay: float) -> void:
	_start_motion()
	_motion.tween_property(body, STRIKE_PATH, REARED_BACK, delay * READY_SHARE)


func _thrust(_kind: StringName) -> void:
	_start_motion()
	_motion.tween_property(body, STRIKE_PATH, THRUST_FORWARD, THRUST_SECONDS)
	_motion.tween_property(body, STRIKE_PATH, 0.0, SETTLE_SECONDS)


func _start_motion() -> void:
	if _motion != null:
		_motion.kill()
	_motion = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
