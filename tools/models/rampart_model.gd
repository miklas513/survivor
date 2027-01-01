extends RefCounted

const StoneBuilder := preload("res://tools/models/stone_builder.gd")
const Cell := StoneBuilder.Cell
const SIDES: Array[float] = [-1.0, 1.0]
const LENGTH := 10.0
const HEIGHT := 3.5
const THICKNESS := 1.5
const SECTIONS := 4
const MERLONS := 7

var _random := RandomNumberGenerator.new()


func build(builder: StoneBuilder) -> void:
	_random.seed = 29
	var wide := LENGTH / SECTIONS
	for section in SECTIONS:
		var x := -LENGTH * 0.5 + wide * (section + 0.5)
		builder.add_block(Vector3(x, HEIGHT * 0.25, 0.0), Vector3(wide + 0.02, HEIGHT * 0.5, THICKNESS), Vector3.ZERO, _shade(), 0.03)
		builder.add_block(Vector3(x, HEIGHT * 0.75, 0.0), Vector3(wide + 0.02, HEIGHT * 0.5, THICKNESS - 0.1), Vector3.ZERO, _shade(), 0.05)
	builder.add_block(Vector3(0.0, 0.22, 0.0), Vector3(LENGTH, 0.44, THICKNESS + 0.5), Vector3.ZERO, 0.82, 0.10)
	builder.add_block(Vector3(0.0, HEIGHT + 0.08, 0.0), Vector3(LENGTH, 0.24, THICKNESS + 0.35), Vector3.ZERO, 1.08, 0.05)
	for merlon in MERLONS:
		var x := (merlon - (MERLONS - 1) * 0.5) * LENGTH / MERLONS
		builder.add_block(Vector3(x, HEIGHT + 0.50, 0.55), Vector3(0.78, 0.66, 0.5), Vector3(0.0, _random.randf_range(-4.0, 4.0), 0.0), _shade(), 0.07)
	for pillar: float in [-LENGTH * 0.5, 0.0]:
		builder.add_block(Vector3(pillar, 1.35, 0.9), Vector3(0.95, 2.7, 0.7), Vector3.ZERO, _shade(), 0.06, 0.82)
	for slit: float in [-2.5, 2.5]:
		_add_slit(builder, slit)
	for stone in 14:
		var place := Vector3(_random.randf_range(-4.6, 4.6), 0.11, 1.05 + _random.randf_range(0.0, 0.5))
		builder.add_block(place, Vector3(0.34, 0.24, 0.28), Vector3(_random.randf_range(-20.0, 20.0), _random.randf_range(0.0, 90.0), 0.0), _shade(), 0.05)


func _shade() -> float:
	return _random.randf_range(0.80, 1.08)


func _add_slit(builder: StoneBuilder, x: float) -> void:
	var z := THICKNESS * 0.5 + 0.02
	var across := Vector3(0.10, 0.0, 0.0)
	var low := Vector3(x, 1.5, z)
	var high := Vector3(x, 2.6, z)
	builder.add_card(Cell.IRON, [low - across, low + across, high + across, high - across], Color(0.04, 0.04, 0.05))
	for side in SIDES:
		builder.add_block(Vector3(x + 0.19 * side, 2.05, z), Vector3(0.16, 1.3, 0.12), Vector3.ZERO, 1.12, 0.02)
	builder.add_block(Vector3(x, 2.76, z), Vector3(0.62, 0.18, 0.16), Vector3.ZERO, 1.12, 0.03)
