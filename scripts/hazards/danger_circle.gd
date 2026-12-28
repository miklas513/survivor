extends Node3D
class_name DangerCircle

const MIN_FILL := 0.01
const FILL_ALPHA := 0.45

@export var color: Color = Color(1.0, 0.25, 0.09, 0.95)

@onready var _fill: MeshInstance3D = $Fill
@onready var _border: MeshInstance3D = $Border


func _ready() -> void:
	_paint(_fill, Color(color, FILL_ALPHA))
	_paint(_border, color)
	hide()


func show_progress(share: float) -> void:
	var fill := clampf(share, MIN_FILL, 1.0)
	_fill.scale = Vector3(fill, 1.0, fill)
	show()


func _paint(part: MeshInstance3D, tint: Color) -> void:
	var material := part.material_override.duplicate() as StandardMaterial3D
	material.albedo_color = tint
	part.material_override = material
