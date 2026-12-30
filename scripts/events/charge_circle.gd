extends Node3D
class_name ChargeCircle

signal charged

const DECAY_FACTOR := 0.5
const COLOR_PARAMETER := &"ring_color"
const PROGRESS_PARAMETER := &"progress"

@export var radius: float = 2.6
@export var charge_seconds: float = 3.0

var charge: float = 0.0
var _finished: bool = false

@onready var _ring: MeshInstance3D = $Ring


func _physics_process(delta: float) -> void:
	if _finished or not RunManager.run_active:
		return
	if _is_hero_inside():
		charge += delta
	else:
		charge = maxf(0.0, charge - delta * DECAY_FACTOR)
	var share := clampf(charge / charge_seconds, 0.0, 1.0)
	_ring.set_instance_shader_parameter(PROGRESS_PARAMETER, share)
	if charge >= charge_seconds:
		_finished = true
		charged.emit()


func set_color(color: Color) -> void:
	_ring.set_instance_shader_parameter(COLOR_PARAMETER, color)


func _is_hero_inside() -> bool:
	var hero := get_tree().get_first_node_in_group("player") as Node3D
	if hero == null:
		return false
	var offset := hero.global_position - global_position
	offset.y = 0.0
	return offset.length() <= radius
