extends Node3D
class_name DangerCircle

const COLOR_PARAMETER := &"color"
const PROGRESS_PARAMETER := &"progress"
const WARNING_MATERIAL: ShaderMaterial = preload("res://assets/materials/danger.tres")

@export var color: Color = Color(1.0, 0.25, 0.09, 0.95)

@onready var _ground: MeshInstance3D = $Ground


func _ready() -> void:
	_ground.material_override = WARNING_MATERIAL
	_ground.set_instance_shader_parameter(COLOR_PARAMETER, color)
	hide()


func show_progress(share: float) -> void:
	_ground.set_instance_shader_parameter(PROGRESS_PARAMETER, clampf(share, 0.0, 1.0))
	show()
