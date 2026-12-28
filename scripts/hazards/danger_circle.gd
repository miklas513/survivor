extends Node3D
class_name DangerCircle

const MIN_FILL := 0.01

@onready var _fill: Node3D = $Fill


func _ready() -> void:
	hide()


func show_progress(share: float) -> void:
	var fill := clampf(share, MIN_FILL, 1.0)
	_fill.scale = Vector3(fill, 1.0, fill)
	show()
