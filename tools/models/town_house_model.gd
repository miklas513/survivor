extends RefCounted

const StoneBuilder := preload("res://tools/models/stone_builder.gd")
const Cell := StoneBuilder.Cell
const SIDES: Array[float] = [-1.0, 1.0]
const WIDE := 4.6
const DEEP := 4.0
const WALL := 2.7
const RIDGE := 2.3
const BEAM := 0.13

var _random := RandomNumberGenerator.new()


func build(builder: StoneBuilder) -> void:
	_random.seed = 77
	builder.add_block(Vector3(0.0, WALL * 0.5, 0.0), Vector3(WIDE, WALL, DEEP), Vector3.ZERO, 0.9, 0.03)
	for x: float in [-WIDE * 0.5, 0.0, WIDE * 0.5]:
		builder.add_rod(Cell.BANNER, Vector3(x, 0.0, DEEP * 0.5), Vector3(x, WALL, DEEP * 0.5), BEAM, BEAM)
	builder.add_rod(Cell.BANNER, Vector3(-WIDE * 0.5, WALL, DEEP * 0.5), Vector3(WIDE * 0.5, WALL, DEEP * 0.5), BEAM, BEAM)
	_add_roof(builder)
	builder.add_block(Vector3(1.2, WALL + 1.9, -0.7), Vector3(0.6, 1.9, 0.6), Vector3.ZERO, 0.95, 0.05)


func _add_roof(builder: StoneBuilder) -> void:
	var slope := Vector2(DEEP * 0.5 + 0.45, RIDGE)
	var tilt := rad_to_deg(atan2(slope.y, slope.x))
	for side in SIDES:
		for row in 5:
			var share := (row + 0.5) / 5.0
			var place := Vector3(0.0, WALL - 0.1 + RIDGE * share, side * slope.x * (1.0 - share))
			var size := Vector3(WIDE + 0.7 + _random.randf_range(-0.08, 0.08), 0.16, slope.length() / 5.0 + 0.10)
			builder.add_block(place, size, Vector3(tilt * side, 0.0, 0.0), _random.randf_range(0.45, 0.60), 0.04)
	for side in SIDES:
		builder.add_rod(Cell.BANNER, Vector3(WIDE * 0.5 * side, WALL, 0.0), Vector3(WIDE * 0.5 * side, WALL + RIDGE - 0.2, 0.0), 1.1, 0.05)
