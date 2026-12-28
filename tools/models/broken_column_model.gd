extends RefCounted

const DRUMS := 3

var _stone: Color
var _shade: Color


func _init(stone: Color, shade: Color) -> void:
	_stone = stone
	_shade = shade


func build(builder: RefCounted) -> void:
	builder.add_box(Vector3(0.0, 0.14, 0.0), Vector3(1.5, 0.28, 1.5), _shade, Vector3(0.0, 8.0, 0.0))
	for drum in DRUMS:
		var place := Vector3(0.04 * drum, 0.56 + 0.56 * drum, -0.03 * drum)
		var color := _stone if drum % 2 == 0 else _shade
		builder.add_tapered_box(place, Vector3(0.86, 0.54, 0.86), 0.97, color, Vector3(0.0, 14.0 * drum, 0.0))
		builder.add_tapered_box(place, Vector3(0.86, 0.5, 0.86), 0.97, color, Vector3(0.0, 45.0 + 14.0 * drum, 0.0))
	builder.add_tapered_box(Vector3(0.1, 2.1, 0.0), Vector3(0.8, 0.3, 0.8), 0.5, _stone, Vector3(0.0, 20.0, 14.0))
	builder.add_tapered_box(Vector3(1.15, 0.36, 0.7), Vector3(0.7, 1.1, 0.7), 0.96, _stone, Vector3(82.0, 40.0, 0.0))
	builder.add_blob(Vector3(-0.95, 0.12, 0.8), Vector3(0.28, 0.2, 0.24), _shade, 5)
