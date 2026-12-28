extends Node3D

const PLACED_SCENERY: Array[NodePath] = [^"Props", ^"Hazards", ^"Decor"]

@export var focus: Node3D
@export var tile_size: float = 80.0

var _home_positions: Dictionary[Node3D, Vector3] = {}


func _ready() -> void:
	_remember_home($Ground)
	for container in PLACED_SCENERY:
		if has_node(container):
			for scenery: Node3D in get_node(container).get_children():
				_remember_home(scenery)


func _process(_delta: float) -> void:
	for node in _home_positions:
		var wrapped := _wrap_near_focus(_home_positions[node])
		if node.global_position != wrapped:
			node.global_position = wrapped
			if node.has_method("restore"):
				node.call("restore")


func _remember_home(node: Node3D) -> void:
	_home_positions[node] = node.global_position


func _wrap_near_focus(home: Vector3) -> Vector3:
	var offset := focus.global_position - home
	offset.y = 0.0
	return home + offset.snappedf(tile_size)
