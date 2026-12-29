extends RefCounted

const StoneBuilder := preload("res://tools/models/stone_builder.gd")
const Cell := StoneBuilder.Cell
const HALF_SIZE := 4.6
const STONES := 26
const BONES := 3
const CANDLE_GROUPS := 2
const FLAME := Color(1.0, 0.62, 0.24, 0.0)

var _random := RandomNumberGenerator.new()
var _variant := 1


func _init(variant: int) -> void:
	_variant = variant
	_random.seed = 40 + variant


func build(builder: StoneBuilder) -> void:
	for heap in 3:
		_add_heap(builder, _spot())
	if _variant % 2 == 0:
		builder.add_flat_card(Cell.CARPET, _spot() * 0.5 + Vector3.UP * 0.022, Vector2(1.9, 3.6), _random.randf_range(0.0, 180.0))
	for pile in BONES:
		builder.add_flat_card(Cell.BONES, _spot() + Vector3.UP * 0.035, Vector2.ONE * _random.randf_range(0.8, 1.15), _random.randf_range(0.0, 360.0), Color(0.85, 0.82, 0.80))
	for group in CANDLE_GROUPS:
		_add_candles(builder, _spot())


func _spot() -> Vector3:
	return Vector3(_random.randf_range(-HALF_SIZE, HALF_SIZE), 0.0, _random.randf_range(-HALF_SIZE, HALF_SIZE))


func _add_heap(builder: StoneBuilder, middle: Vector3) -> void:
	for stone in STONES / 3:
		var away := Vector3(_random.randfn(0.0, 0.42), 0.0, _random.randfn(0.0, 0.42))
		var size := _random.randf_range(0.08, 0.24)
		var turn := Vector3(_random.randf_range(-20.0, 20.0), _random.randf_range(0.0, 180.0), _random.randf_range(-20.0, 20.0))
		builder.add_block(middle + away + Vector3.UP * size * 0.28, Vector3(size * 1.3, size * 0.75, size), turn, _random.randf_range(1.5, 2.3), size * 0.16)


func _add_candles(builder: StoneBuilder, middle: Vector3) -> void:
	for candle in 4:
		var place := middle + Vector3(_random.randf_range(-0.22, 0.22), 0.0, _random.randf_range(-0.22, 0.22))
		var tall := _random.randf_range(0.10, 0.24)
		builder.add_rod(Cell.WAX, place, place + Vector3.UP * tall, 0.032, 0.028)
		builder.add_rod(Cell.WAX, place + Vector3.UP * tall, place + Vector3.UP * (tall + 0.10), 0.020, 0.002, FLAME)
