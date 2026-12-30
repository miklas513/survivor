extends RefCounted

const StoneBuilder := preload("res://tools/models/stone_builder.gd")
const SIDES: Array[float] = [-1.0, 1.0]
const HALF_LENGTH := 9.6
const STONES := 24
const SHORE := 1.62
const LOOSE_REACH := 0.62

var _random := RandomNumberGenerator.new()


func build(builder: StoneBuilder) -> void:
	_random.seed = 133
	for side in SIDES:
		for stone in STONES:
			_add_stone(builder, side, stone)


func _add_stone(builder: StoneBuilder, side: float, stone: int) -> void:
	var along := lerpf(-HALF_LENGTH, HALF_LENGTH, (stone + _random.randf_range(0.1, 0.9)) / STONES)
	var is_loose := stone % 3 == 2
	var away := SHORE + (_random.randf_range(0.30, LOOSE_REACH) if is_loose else _random.randf_range(0.0, 0.10))
	var tall := _random.randf_range(0.12, 0.24) if is_loose else _random.randf_range(0.26, 0.50)
	var size := Vector3(tall * _random.randf_range(1.1, 2.0), tall, tall * _random.randf_range(0.8, 1.05))
	size.z = minf(size.z, (away - 1.42) * 2.0)
	var turn := Vector3(_random.randf_range(4.0, 20.0) * side, _random.randf_range(-24.0, 24.0), _random.randf_range(-16.0, 16.0))
	builder.add_block(Vector3(along, tall * 0.28, away * side), size, turn, _random.randf_range(0.42, 0.80), 0.04, 0.66)
