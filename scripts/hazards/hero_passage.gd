extends StaticBody3D


func _ready() -> void:
	var hero := get_tree().get_first_node_in_group("player") as PhysicsBody3D
	if hero != null:
		hero.add_collision_exception_with(self)
