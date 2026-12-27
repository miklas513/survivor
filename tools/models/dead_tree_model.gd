extends RefCounted

var _wood: Color
var _dark_wood: Color


func _init(wood: Color, dark_wood: Color) -> void:
	_wood = wood
	_dark_wood = dark_wood


func build(builder: RefCounted) -> void:
	builder.add_tapered_box(Vector3(0.0, 0.9, 0.0), Vector3(0.46, 1.8, 0.46), 0.55, _wood, Vector3(0.0, 15.0, 4.0))
	builder.add_tapered_box(Vector3(-0.2, 2.2, 0.0), Vector3(0.25, 1.1, 0.25), 0.4, _wood, Vector3(0.0, 0.0, 14.0))
	_add_branch(builder, Vector3(0.38, 1.75, 0.05), 0.95, Vector3(0.0, 0.0, -50.0))
	_add_branch(builder, Vector3(0.78, 2.22, 0.05), 0.6, Vector3(0.0, 0.0, -12.0))
	_add_branch(builder, Vector3(-0.52, 1.5, 0.1), 0.8, Vector3(0.0, 0.0, 58.0))
	_add_branch(builder, Vector3(-0.05, 1.6, 0.4), 0.75, Vector3(52.0, 0.0, 0.0))
	for turn in [0.0, 120.0, 240.0]:
		var direction := Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(turn))
		builder.add_cone(direction * 0.35 + Vector3.UP * 0.08, 0.16, 0.6, _dark_wood, Vector3(-80.0, turn, 0.0), 4)


func _add_branch(builder: RefCounted, center: Vector3, length: float, turn: Vector3) -> void:
	builder.add_tapered_box(center, Vector3(0.14, length, 0.14), 0.4, _dark_wood, turn)
