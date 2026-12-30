extends RefCounted

const StoneBuilder := preload("res://tools/models/stone_builder.gd")
const Cell := StoneBuilder.Cell
const SIDES: Array[float] = [-1.0, 1.0]
const LENGTH := 3.3
const THICKNESS := 0.84
const HEIGHTS: Array[float] = [2.12, 2.02, 1.52, 0.92]
const RUBBLE := 7

var _random := RandomNumberGenerator.new()


func build(builder: StoneBuilder) -> void:
	_random.seed = 61
	builder.add_block(Vector3(0.0, 0.17, 0.0), Vector3(LENGTH + 0.05, 0.36, 1.08), Vector3.ZERO, 0.78, 0.07)
	var width := LENGTH / HEIGHTS.size()
	for index in HEIGHTS.size():
		var x := width * (index + 0.5) - LENGTH * 0.5
		builder.add_block(Vector3(x, HEIGHTS[index] * 0.5, 0.0), Vector3(width + 0.02, HEIGHTS[index], THICKNESS), Vector3.ZERO, _shade(), 0.07, 0.97)
	_add_cornice(builder)
	for side in SIDES:
		_add_relief(builder, side)
		_add_loose_blocks(builder, side)
	_add_rubble(builder)


func _shade() -> float:
	return _random.randf_range(0.82, 1.10)


func _add_cornice(builder: StoneBuilder) -> void:
	builder.add_block(Vector3(-1.12, 2.12, 0.0), Vector3(1.04, 0.16, 1.02), Vector3(0.0, 0.0, 1.5), 1.05, 0.05)
	builder.add_block(Vector3(-0.42, 2.03, 0.05), Vector3(0.52, 0.17, 0.96), Vector3(0.0, 7.0, -5.0), 0.92, 0.05)
	builder.add_block(Vector3(0.42, 1.60, -0.08), Vector3(0.62, 0.22, 0.66), Vector3(4.0, 16.0, 3.0), 1.0, 0.07)
	builder.add_block(Vector3(1.16, 0.98, 0.06), Vector3(0.56, 0.24, 0.60), Vector3(-5.0, 24.0, -7.0), 0.9, 0.07)


func _add_relief(builder: StoneBuilder, side: float) -> void:
	var z := (THICKNESS * 0.5 + 0.012) * side
	for panel: Vector3 in [Vector3(-1.24, 0.42, 1.90), Vector3(-0.50, 0.42, 1.82), Vector3(0.36, 0.42, 1.42)]:
		var across := Vector3(0.30 * side, 0.0, 0.0)
		var low := Vector3(panel.x, panel.y, z)
		var high := Vector3(panel.x, panel.z, z)
		builder.add_card(Cell.BANNER, [low - across, low + across, high + across, high - across], Color.WHITE * _shade(), 0.0, (panel.z - panel.y) / 1.5)


func _add_loose_blocks(builder: StoneBuilder, side: float) -> void:
	for place: Vector2 in [Vector2(-0.88, 1.30), Vector2(-0.10, 0.62), Vector2(0.80, 0.70), Vector2(1.30, 0.55)]:
		var size := Vector3(_random.randf_range(0.20, 0.36), 0.30, 0.12)
		builder.add_block(Vector3(place.x, place.y, THICKNESS * 0.5 * side), size, Vector3(0.0, _random.randf_range(-6.0, 6.0), _random.randf_range(-3.0, 3.0)), _shade() * 1.05, 0.03)


func _add_rubble(builder: StoneBuilder) -> void:
	for stone in RUBBLE:
		var place := Vector3(_random.randf_range(0.3, 1.6), 0.10, SIDES[stone % 2] * _random.randf_range(0.50, 0.66))
		var turn := Vector3(_random.randf_range(-24.0, 24.0), _random.randf_range(0.0, 90.0), _random.randf_range(-16.0, 16.0))
		builder.add_block(place, Vector3(0.32, 0.24, 0.26) * _random.randf_range(0.7, 1.2), turn, _shade(), 0.05, 0.85)
