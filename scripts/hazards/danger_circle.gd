extends Node3D
class_name DangerCircle

const COLOR_PARAMETER := &"color"
const PROGRESS_PARAMETER := &"progress"
const WARNING_MATERIAL: ShaderMaterial = preload("res://assets/materials/danger.tres")

@export var color: Color = Color(1.0, 0.25, 0.09, 0.95)

var _material: ShaderMaterial = null

@onready var _ground: MeshInstance3D = $Ground


func _ready() -> void:
	_material = WARNING_MATERIAL.duplicate() as ShaderMaterial
	_material.set_shader_parameter(COLOR_PARAMETER, color)
	_ground.material_override = _material
	hide()


func show_progress(share: float) -> void:
	_material.set_shader_parameter(PROGRESS_PARAMETER, clampf(share, 0.0, 1.0))
	show()
