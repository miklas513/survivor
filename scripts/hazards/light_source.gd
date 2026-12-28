extends MeshInstance3D

@export var light_radius: float = 9.0


func _ready() -> void:
	add_to_group(&"light_sources")
