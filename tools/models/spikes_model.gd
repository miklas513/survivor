extends RefCounted

const StoneBuilder := preload("res://tools/models/stone_builder.gd")
const Cell := StoneBuilder.Cell
const GRATE := 3.1
const SPIKES := 4
const WIDTH := 0.115

var _random := RandomNumberGenerator.new()


func build(builder: StoneBuilder) -> void:
	_random.seed = 78
	for column in SPIKES:
		for row in SPIKES:
			var foot := Vector3(column - 1.5, 0.0, row - 1.5) * GRATE / SPIKES
			var tall := _random.randf_range(0.94, 1.08)
			var lean := Vector3(_random.randf_range(-0.05, 0.05), 0.0, _random.randf_range(-0.05, 0.05))
			builder.add_rod(Cell.IRON, foot, foot + lean + Vector3.UP * tall, WIDTH, 0.004)
