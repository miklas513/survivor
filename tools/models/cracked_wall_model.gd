extends RefCounted

const StoneBuilder := preload("res://tools/models/stone_builder.gd")
const Cell := StoneBuilder.Cell
const SIDES: Array[float] = [-1.0, 1.0]
const LENGTH := 9.7
const THICKNESS := 0.76
const HEIGHTS: Array[float] = [1.74, 1.50, 1.12, 1.56, 1.78, 1.20, 0.92, 1.48]
const CRACK_PLACES: Array[Vector2] = [Vector2(-3.0, 1.25), Vector2(-0.35, 1.45), Vector2(2.05, 1.05), Vector2(4.0, 1.20)]
const EMBER := Color(1.0, 0.92, 0.85)
const FALLEN_STONES := 12

var _random := RandomNumberGenerator.new()


func build(builder: StoneBuilder) -> void:
	_random.seed = 31
	var width := LENGTH / HEIGHTS.size()
	for index in HEIGHTS.size():
		var x := -LENGTH * 0.5 + width * (index + 0.5)
		var turn := Vector3(_random.randf_range(-3.0, 3.0), _random.randf_range(-5.0, 5.0), _random.randf_range(-3.0, 3.0))
		builder.add_block(Vector3(x, HEIGHTS[index] * 0.5, 0.0), Vector3(width + 0.03, HEIGHTS[index], THICKNESS), turn, _shade(), 0.05)
		builder.add_block(Vector3(x + _random.randf_range(-0.3, 0.3), HEIGHTS[index] + 0.10, _random.randf_range(-0.08, 0.08)), Vector3(_random.randf_range(0.45, 0.75), 0.26, 0.62), turn * 3.0, _shade(), 0.05)
	builder.add_block(Vector3(0.0, 0.13, 0.0), Vector3(LENGTH, 0.26, 0.98), Vector3.ZERO, 0.8, 0.08)
	for stone in FALLEN_STONES:
		var place := Vector3(_random.randf_range(-4.4, 4.4), 0.11, SIDES[stone % 2] * _random.randf_range(0.46, 0.58))
		builder.add_block(place, Vector3(0.34, 0.24, 0.26), Vector3(_random.randf_range(-25.0, 25.0), _random.randf_range(0.0, 90.0), 0.0), _shade(), 0.04)
	for side in SIDES:
		for crack in CRACK_PLACES:
			_add_crack(builder, crack.x * side, crack.y, side)


func _shade() -> float:
	return _random.randf_range(0.78, 1.12)


func _add_crack(builder: StoneBuilder, x: float, height: float, side: float) -> void:
	var z := (THICKNESS * 0.5 + 0.075) * side
	var across := Vector3(height * 0.50 * side, 0.0, 0.0)
	var low := Vector3(x, 0.20, z)
	var high := Vector3(x, 0.20 + height, z)
	builder.add_card(Cell.CRACK, [low - across, low + across, high + across, high - across], EMBER)
