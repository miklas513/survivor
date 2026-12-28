extends RefCounted

var _stone: Color
var _shade: Color
var _light: Color


func _init(stone: Color, shade: Color, light: Color) -> void:
	_stone = stone
	_shade = shade
	_light = light


func build(builder: RefCounted) -> void:
	builder.add_box(Vector3(0.0, 0.13, 0.0), Vector3(1.0, 0.26, 1.0), _shade)
	builder.add_tapered_box(Vector3(0.0, 0.86, 0.0), Vector3(0.52, 1.3, 0.52), 0.65, _stone)
	builder.add_box(Vector3(0.0, 1.54, 0.0), Vector3(0.72, 0.14, 0.72), _shade)
	builder.add_gem(Vector3(0.0, 2.06, 0.0), 0.3, 0.9, _light, 6)
	for side in [-1.0, 1.0]:
		for front in [-1.0, 1.0]:
			builder.add_cone(Vector3(0.3 * side, 1.86, 0.3 * front), 0.07, 0.62, _stone, Vector3.ZERO, 4)
