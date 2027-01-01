extends RefCounted

const StoneBuilder := preload("res://tools/models/stone_builder.gd")
const Cell := StoneBuilder.Cell
const SIDES: Array[float] = [-1.0, 1.0]
const STONES := 9
const RADIUS := 1.0

var _random := RandomNumberGenerator.new()


func build(builder: StoneBuilder) -> void:
	_random.seed = 43
	builder.add_block(Vector3(0.0, 0.11, 0.0), Vector3(1.75, 0.24, 1.75), Vector3(0.0, 20.0, 0.0), 0.72, 0.05)
	builder.add_block(Vector3(0.0, 0.10, 0.0), Vector3(1.75, 0.24, 1.75), Vector3(0.0, 65.0, 0.0), 0.78, 0.05)
	for stone in STONES:
		var angle := 360.0 * stone / STONES
		var place := Vector3.BACK.rotated(Vector3.UP, deg_to_rad(angle)) * RADIUS + Vector3.UP * 0.17
		var tall := _random.randf_range(0.34, 0.46)
		builder.add_block(place, Vector3(0.64, tall, 0.36), Vector3(0.0, angle + _random.randf_range(-5.0, 5.0), 0.0), _random.randf_range(0.85, 1.12), 0.06)
