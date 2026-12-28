extends Node3D

const HAZARDS := ^"Hazards"

@export var focus: Node3D
@export var tile_size: float = 80.0

var _home_positions: Dictionary[Node3D, Vector3] = {}


func _ready() -> void:
	_remember_home($Ground)
	for prop: Node3D in $Props.get_children():
		_remember_home(prop)
	if has_node(HAZARDS):
		for hazard: Node3D in get_node(HAZARDS).get_children():
			_remember_home(hazard)


func _process(_delta: float) -> void:
	for node in _home_positions:
		var wrapped := _wrap_near_focus(_home_positions[node])
		if node.global_position != wrapped:
			node.global_position = wrapped


func _remember_home(node: Node3D) -> void:
	_home_positions[node] = node.global_position


func _wrap_near_focus(home: Vector3) -> Vector3:
	var offset := focus.global_position - home
	offset.y = 0.0
	return home + offset.snappedf(tile_size)
