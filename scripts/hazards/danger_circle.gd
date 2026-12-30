extends Node3D
class_name DangerCircle

const COLOR_PARAMETER := &"color"
const PROGRESS_PARAMETER := &"progress"
const OBJECT_SIZE_PARAMETER := &"object_size"
const GROUND_LOOK: ShaderMaterial = preload("res://assets/materials/danger.tres")
const AROUND_OBJECT_LOOK: ShaderMaterial = preload("res://assets/materials/danger_around.tres")

@export var color: Color = Color(1.0, 0.16, 0.1, 0.95)
@export var object_size: Vector3 = Vector3.ZERO

@onready var _ground: MeshInstance3D = $Ground


func _ready() -> void:
	_ground.material_override = GROUND_LOOK
	if object_size != Vector3.ZERO:
		_ground.material_override = AROUND_OBJECT_LOOK
		_ground.set_instance_shader_parameter(OBJECT_SIZE_PARAMETER, object_size)
	_ground.set_instance_shader_parameter(COLOR_PARAMETER, color)
	hide()


func show_progress(share: float) -> void:
	_ground.set_instance_shader_parameter(PROGRESS_PARAMETER, clampf(share, 0.0, 1.0))
	show()
