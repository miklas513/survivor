extends RefCounted

const StoneBuilder := preload("res://tools/models/stone_builder.gd")
const Cell := StoneBuilder.Cell
const SIDES: Array[float] = [-1.0, 1.0]
const LENGTH := 10.2
const THICKNESS := 0.78
const SECTIONS: Array[float] = [1.62, 1.70, 1.42, 1.02, 1.55, 1.68]
const PILLAR_PLACES: Array[float] = [-4.6, 0.55, 4.6]
const MERLONS: Array[Vector3] = [
	Vector3(-3.55, 1.62, 0.0), Vector3(-2.55, 1.66, -3.0), Vector3(-1.35, 1.64, 5.0), Vector3(2.35, 1.52, -6.0), Vector3(3.45, 1.66, 2.0)
]
const LOOSE_STONES := 16
const FLAME := Color(1.0, 0.50, 0.16, 0.0)

var _random := RandomNumberGenerator.new()


func build(builder: StoneBuilder) -> void:
	_random.seed = 23
	_add_body(builder)
	for place in PILLAR_PLACES:
		_add_pillar(builder, place)
	for merlon in MERLONS:
		builder.add_block(Vector3(merlon.x, merlon.y + 0.20, 0.0), Vector3(0.62, 0.46, THICKNESS + 0.10), Vector3(0.0, merlon.z, merlon.z * 0.5), _shade(), 0.07)
	_add_loose_stones(builder)
	for side in SIDES:
		_add_banner(builder, -2.55, side)
		_add_torch(builder, 0.55, side)
		_add_slit(builder, 2.75, side)


func _shade() -> float:
	return _random.randf_range(0.80, 1.08)


func _add_body(builder: StoneBuilder) -> void:
	var width := LENGTH / SECTIONS.size()
	for index in SECTIONS.size():
		var x := -LENGTH * 0.5 + width * (index + 0.5)
		builder.add_block(Vector3(x, SECTIONS[index] * 0.5, 0.0), Vector3(width + 0.02, SECTIONS[index], THICKNESS), Vector3.ZERO, _shade(), 0.05)
	builder.add_block(Vector3(0.0, 0.15, 0.0), Vector3(LENGTH - 0.3, 0.30, 1.02), Vector3.ZERO, 0.82, 0.08)


func _add_pillar(builder: StoneBuilder, x: float) -> void:
	builder.add_block(Vector3(x, 0.20, 0.0), Vector3(1.02, 0.40, 1.14), Vector3.ZERO, 0.85, 0.07)
	builder.add_block(Vector3(x, 1.12, 0.0), Vector3(0.84, 1.55, 0.98), Vector3.ZERO, _shade(), 0.03, 0.92)
	builder.add_block(Vector3(x, 1.96, 0.0), Vector3(0.98, 0.18, 1.12), Vector3.ZERO, 1.05, 0.04)
	builder.add_block(Vector3(x, 2.20, 0.0), Vector3(0.80, 0.32, 0.92), Vector3(0.0, _random.randf_range(-4.0, 4.0), 0.0), 0.95, 0.13)


func _add_loose_stones(builder: StoneBuilder) -> void:
	for stone in LOOSE_STONES:
		var x := _random.randf_range(-4.2, 4.2)
		var side := SIDES[stone % 2]
		var size := Vector3(_random.randf_range(0.30, 0.52), 0.24, 0.12)
		var turn := Vector3(0.0, _random.randf_range(-5.0, 5.0), _random.randf_range(-3.0, 3.0))
		builder.add_block(Vector3(x, 0.45 + 0.3 * (stone % 3), THICKNESS * 0.5 * side), size, turn, _shade() * 1.05, 0.03)
	for stone in 6:
		var place := Vector3(1.05 + 0.32 * stone - 0.9 * (stone % 2), 0.09, SIDES[stone % 2] * _random.randf_range(0.48, 0.56))
		builder.add_block(place, Vector3(0.26, 0.20, 0.22), Vector3(_random.randf_range(-20.0, 20.0), _random.randf_range(0.0, 90.0), 0.0), _shade(), 0.04)
	builder.add_block(Vector3(0.0 - 0.15, 1.12, 0.10), Vector3(0.42, 0.26, 0.40), Vector3(0.0, 24.0, 9.0), 1.0, 0.05)


func _add_banner(builder: StoneBuilder, x: float, side: float) -> void:
	var facing := Vector3(0.0, 0.0, side)
	var top := Vector3(x, 1.66, (THICKNESS * 0.5 + 0.13) * side)
	builder.add_rod(Cell.IRON, top + Vector3(-0.50, 0.02, 0.0), top + Vector3(0.50, 0.02, 0.0), 0.028, 0.028)
	builder.add_cloth(top, Vector3(0.40 * side, 0.0, 0.0), facing, 1.42, 4)


func _add_torch(builder: StoneBuilder, x: float, side: float) -> void:
	var root := Vector3(x, 1.12, 0.46 * side)
	var head := root + Vector3(0.0, 0.22, 0.17 * side)
	builder.add_rod(Cell.IRON, root, head, 0.022, 0.034)
	builder.add_rod(Cell.IRON, head, head + Vector3.UP * 0.10, 0.055, 0.10)
	builder.add_rod(Cell.WAX, head + Vector3.UP * 0.08, head + Vector3.UP * 0.42, 0.085, 0.006, FLAME)


func _add_slit(builder: StoneBuilder, x: float, side: float) -> void:
	var z := (THICKNESS * 0.5 + 0.004) * side
	var across := Vector3(0.075 * side, 0.0, 0.0)
	var low := Vector3(x, 0.62, z)
	var high := Vector3(x, 1.26, z)
	builder.add_card(Cell.IRON, [low - across, low + across, high + across, high - across], Color(0.04, 0.04, 0.05))
	for edge in SIDES:
		builder.add_block(Vector3(x + 0.13 * edge, 0.94, z), Vector3(0.10, 0.76, 0.09), Vector3.ZERO, 1.12, 0.02)
	builder.add_block(Vector3(x, 1.36, z), Vector3(0.44, 0.13, 0.12), Vector3.ZERO, 1.12, 0.03)
