extends RefCounted

var _main: Color
var _second: Color
var _third: Color
var _rock: Color


func _init(main: Color, second: Color, third: Color, rock: Color) -> void:
	_main = main
	_second = second
	_third = third
	_rock = rock


func build(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 0.1, 0.0), Vector3(0.75, 0.24, 0.66), _rock, 7)
	builder.add_gem(Vector3(0.0, 0.9, 0.0), 0.28, 1.9, _main, 6)
	_add_shard(builder, Vector3(-0.38, 0.55, 0.1), 1.2, _second, Vector3(8.0, 0.0, 24.0))
	_add_shard(builder, Vector3(0.4, 0.5, 0.05), 1.1, _main, Vector3(-6.0, 0.0, -28.0))
	_add_shard(builder, Vector3(0.08, 0.42, 0.42), 0.95, _third, Vector3(30.0, 0.0, -6.0))
	_add_shard(builder, Vector3(-0.1, 0.45, -0.4), 1.0, _second, Vector3(-30.0, 0.0, 8.0))


func _add_shard(builder: RefCounted, place: Vector3, length: float, color: Color, tilt: Vector3) -> void:
	builder.add_cone(place, 0.2, length, color, tilt, 5)
