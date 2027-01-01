extends RefCounted

const StoneBuilder := preload("res://tools/models/stone_builder.gd")
const Cell := StoneBuilder.Cell
const SIDES: Array[float] = [-1.0, 1.0]
const HALF := 0.62
const DECK := 2.35
const ROOF := 3.75

var _random := RandomNumberGenerator.new()


func build(builder: StoneBuilder) -> void:
	_random.seed = 11
	builder.add_block(Vector3(0.0, 0.60, 0.0), Vector3(1.55, 0.95, 1.55), Vector3.ZERO, 0.95, 0.10, 0.88)
	for x in SIDES:
		for z in SIDES:
			builder.add_rod(Cell.BANNER, Vector3(HALF * x, 0.9, HALF * z), Vector3(HALF * 1.1 * x, ROOF, HALF * 1.1 * z), 0.12, 0.10)
	for side in SIDES:
		builder.add_rod(Cell.BANNER, Vector3(-HALF, 1.05, HALF * side), Vector3(HALF, 2.2, HALF * side), 0.07, 0.07)
		builder.add_rod(Cell.BANNER, Vector3(HALF * side, 2.2, -HALF), Vector3(HALF * side, 1.05, HALF), 0.07, 0.07)
	_add_deck(builder)
	_add_roof(builder)


func _add_deck(builder: StoneBuilder) -> void:
	for plank in 6:
		var x := (plank - 2.5) * 0.32
		builder.add_rod(Cell.BANNER, Vector3(x, DECK, -0.98), Vector3(x, DECK, 0.98), 0.16, 0.16)
	for side in SIDES:
		for rail: float in [0.34, 0.62]:
			builder.add_rod(Cell.BANNER, Vector3(-0.98, DECK + rail, 0.96 * side), Vector3(0.98, DECK + rail, 0.96 * side), 0.12, 0.12)
			builder.add_rod(Cell.BANNER, Vector3(0.96 * side, DECK + rail, -0.98), Vector3(0.96 * side, DECK + rail, 0.98), 0.12, 0.12)


func _add_roof(builder: StoneBuilder) -> void:
	for beam in 12:
		var angle := TAU * beam / 12.0
		var eave := Vector3(cos(angle) * 1.25, ROOF - 0.15, sin(angle) * 1.25)
		builder.add_rod(Cell.BANNER, eave, Vector3(0.0, ROOF + 0.95, 0.0), 0.36, 0.05, Color(0.75, 0.70, 0.68) * _random.randf_range(0.8, 1.1) + Color(0.0, 0.0, 0.0, 1.0))
	builder.add_rod(Cell.IRON, Vector3(0.0, ROOF + 0.85, 0.0), Vector3(0.0, ROOF + 1.35, 0.0), 0.06, 0.01)
