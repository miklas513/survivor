extends RefCounted

var _stone: Color
var _shade: Color
var _trim: Color
var _top: Color


func _init(stone: Color, shade: Color, trim: Color, top: Color) -> void:
	_stone = stone
	_shade = shade
	_trim = trim
	_top = top


func build(builder: RefCounted) -> void:
	builder.add_box(Vector3(0.0, 0.16, 0.0), Vector3(1.5, 0.32, 1.5), _shade)
	builder.add_box(Vector3(0.0, 0.42, 0.0), Vector3(1.16, 0.26, 1.16), _stone)
	builder.add_tapered_box(Vector3(0.0, 1.7, 0.0), Vector3(0.86, 2.4, 0.86), 0.72, _stone)
	builder.add_tapered_box(Vector3(0.0, 3.1, 0.0), Vector3(0.62, 0.44, 0.62), 0.05, _top)
	for side in 4:
		var turn := Vector3(0.0, 90.0 * side, 0.0)
		var direction := Vector3.BACK.rotated(Vector3.UP, deg_to_rad(turn.y))
		for mark in 3:
			builder.add_box(direction * (0.42 - 0.03 * mark) + Vector3.UP * (0.95 + 0.6 * mark), Vector3(0.36, 0.1, 0.05), _trim, turn)
			builder.add_box(direction * (0.41 - 0.03 * mark) + Vector3.UP * (1.18 + 0.6 * mark), Vector3(0.09, 0.22, 0.05), _trim, turn)
