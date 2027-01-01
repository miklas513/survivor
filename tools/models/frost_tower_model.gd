extends RefCounted

const StoneBuilder := preload("res://tools/models/stone_builder.gd")
const Cell := StoneBuilder.Cell
const SIDES: Array[float] = [-1.0, 1.0]
const ICE := Color(0.09, 0.32, 0.56)
const GLOWING_ICE := Color(0.12, 0.42, 0.75, 0.55)
const SHARDS := 7

var _random := RandomNumberGenerator.new()


func build(builder: StoneBuilder) -> void:
	_random.seed = 19
	builder.add_block(Vector3(0.0, 0.50, 0.0), Vector3(1.50, 0.8, 1.50), Vector3(0.0, 45.0, 0.0), 0.86, 0.10, 0.9)
	builder.add_block(Vector3(0.0, 1.35, 0.0), Vector3(1.05, 1.5, 1.05), Vector3.ZERO, 0.98, 0.07, 0.86)
	builder.add_block(Vector3(0.0, 2.18, 0.0), Vector3(1.35, 0.26, 1.35), Vector3.ZERO, 1.10, 0.07)
	for corner_x in SIDES:
		for corner_z in SIDES:
			var foot := Vector3(0.52 * corner_x, 2.25, 0.52 * corner_z)
			builder.add_rod(Cell.IRON, foot, foot + Vector3(0.16 * corner_x, 0.75, 0.16 * corner_z), 0.11, 0.02)
	builder.add_rod(Cell.WAX, Vector3(0.0, 2.25, 0.0), Vector3(0.05, 2.85, 0.0), 0.14, 0.25, GLOWING_ICE)
	builder.add_rod(Cell.WAX, Vector3(0.05, 2.85, 0.0), Vector3(0.0, 4.25, 0.05), 0.25, 0.01, GLOWING_ICE)
	for shard in SHARDS:
		var angle := TAU * shard / SHARDS + _random.randf_range(-0.2, 0.2)
		var way := Vector3(cos(angle), 0.0, sin(angle))
		var foot := way * 0.24 + Vector3.UP * 2.25
		var tip := foot + way * _random.randf_range(0.35, 0.60) + Vector3.UP * _random.randf_range(0.65, 1.25)
		builder.add_rod(Cell.WAX, foot, tip, _random.randf_range(0.10, 0.16), 0.01, ICE)
	for shard in 5:
		var angle := TAU * shard / 5.0 + 0.4
		var foot := Vector3(cos(angle) * 0.72, 0.1, sin(angle) * 0.72)
		builder.add_rod(Cell.WAX, foot, foot * 1.35 + Vector3.UP * _random.randf_range(0.45, 0.85), 0.13, 0.01, ICE)
