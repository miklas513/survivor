extends RefCounted

const StoneBuilder := preload("res://tools/models/stone_builder.gd")
const Cell := StoneBuilder.Cell
const SIDES: Array[float] = [-1.0, 1.0]
const ROWS := 5
const COLUMNS := 3
const SPAN := 4.6
const WALK_HALF_WIDTH := 2.05
const KERB_WIDTH := 0.44
const GAP := 0.045
const PATH_TINT := 0.90
const KERB_STONES := 5

var _random := RandomNumberGenerator.new()


func build(builder: StoneBuilder) -> void:
	_random.seed = 91
	for row in ROWS:
		_add_row(builder, row)
	for side in SIDES:
		_add_kerb(builder, side)
		_add_steps(builder, side)


func _add_row(builder: StoneBuilder, row: int) -> void:
	var deep := SPAN / ROWS
	var middle := (row - (ROWS - 1) * 0.5) * deep
	var cuts: Array[float] = [-WALK_HALF_WIDTH]
	for column in COLUMNS - 1:
		var even := lerpf(-WALK_HALF_WIDTH, WALK_HALF_WIDTH, (column + 1.0) / COLUMNS)
		cuts.append(even + (0.42 if row % 2 == 0 else -0.42) + _random.randf_range(-0.24, 0.24))
	cuts.append(WALK_HALF_WIDTH)
	for column in COLUMNS:
		var wide := cuts[column + 1] - cuts[column] - GAP
		var place := Vector3((cuts[column] + cuts[column + 1]) * 0.5, 0.075 + _random.randf_range(-0.012, 0.012), middle)
		var turn := Vector3(_random.randf_range(-2.0, 2.0), _random.randf_range(-2.4, 2.4), _random.randf_range(-0.8, 0.8))
		builder.add_block(place, Vector3(wide, 0.17, deep - GAP), turn, _random.randf_range(0.50, 1.0) * PATH_TINT, 0.03)


func _add_kerb(builder: StoneBuilder, side: float) -> void:
	var long := (SPAN + 0.3) / KERB_STONES
	for stone in KERB_STONES:
		var place := Vector3((WALK_HALF_WIDTH + KERB_WIDTH * 0.5) * side, 0.15, (stone - (KERB_STONES - 1) * 0.5) * long)
		var tall := 0.36 + 0.05 * (stone % 2) + _random.randf_range(-0.03, 0.03)
		var turn := Vector3(_random.randf_range(-2.0, 2.0), _random.randf_range(-3.0, 3.0), _random.randf_range(-2.0, 2.0))
		builder.add_block(place, Vector3(KERB_WIDTH, tall, long - GAP), turn, _random.randf_range(0.82, 1.0), 0.05, 0.92)
		if stone % 2 == 1:
			_add_clamp(builder, place + Vector3.UP * (tall * 0.5 + 0.012))


func _add_clamp(builder: StoneBuilder, place: Vector3) -> void:
	builder.add_flat_card(Cell.IRON, place, Vector2(0.09, 0.72), 0.0, Color(0.8, 0.8, 0.8))
	for side in SIDES:
		builder.add_flat_card(Cell.IRON, place + Vector3(0.0, 0.002, 0.36 * side), Vector2(0.26, 0.09), 0.0, Color(0.8, 0.8, 0.8))


func _add_steps(builder: StoneBuilder, side: float) -> void:
	for stone in COLUMNS + 1:
		var place := Vector3((stone - 1.5) * 1.12 + _random.randf_range(-0.1, 0.1), 0.0, (SPAN * 0.5 + 0.22) * side)
		builder.add_block(place, Vector3(1.0, 0.16, 0.44), Vector3(4.0 * side, _random.randf_range(-6.0, 6.0), 0.0), _random.randf_range(0.55, 0.72), 0.03, 0.9)
