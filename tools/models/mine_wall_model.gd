extends RefCounted

const StoneBuilder := preload("res://tools/models/stone_builder.gd")
const Cell := StoneBuilder.Cell
const SIDES: Array[float] = [-1.0, 1.0]
const LENGTH := 11.2
const BOULDERS := 8
const FRAMES: Array[float] = [-5.05, -1.75, 1.75, 5.05]
const LAMP_FRAMES: Array[int] = [1, 2]
const HALF_DEPTH := 0.98
const SEAMS: Array[Vector2] = [Vector2(-3.5, 0.95), Vector2(3.3, 1.05)]
const FLAME := Color(1.0, 0.52, 0.16, 0.0)
const VEIN_CARDS := 3
const CRYSTAL_COLOR := Color(0.115, 0.215, 0.300)

var _random := RandomNumberGenerator.new()


func build(builder: StoneBuilder) -> void:
	_random.seed = 31
	builder.add_block(Vector3(0.0, 0.55, 0.0), Vector3(LENGTH - 0.5, 1.10, 1.50), Vector3.ZERO, 0.72, 0.12, 0.92)
	for boulder in BOULDERS:
		_add_boulders(builder, (LENGTH - 1.3) * (boulder / float(BOULDERS - 1) - 0.5))
	for frame in FRAMES.size():
		_add_frame(builder, FRAMES[frame], frame in LAMP_FRAMES)
	for seam in SEAMS:
		for side in SIDES:
			_add_seam(builder, seam, side)
	_add_rubble(builder)


func _add_boulders(builder: StoneBuilder, x: float) -> void:
	for side in SIDES:
		var tall := _random.randf_range(1.05, 1.60)
		var size := Vector3(_random.randf_range(1.15, 1.55), tall, _random.randf_range(0.80, 0.98))
		var turn := Vector3(_random.randf_range(-5.0, 5.0), _random.randf_range(-20.0, 20.0), _random.randf_range(-7.0, 7.0))
		builder.add_block(Vector3(x + _random.randf_range(-0.15, 0.15), tall * 0.5, 0.50 * side), size, turn, _random.randf_range(0.75, 1.0), 0.13, 0.80)
	var crest := Vector3(_random.randf_range(0.95, 1.35), _random.randf_range(0.75, 1.10), _random.randf_range(0.95, 1.25))
	builder.add_block(Vector3(x, 1.55, 0.0), crest, Vector3(_random.randf_range(-8.0, 8.0), _random.randf_range(0.0, 90.0), _random.randf_range(-9.0, 9.0)), _random.randf_range(1.05, 1.30), 0.16, 0.68)


func _add_frame(builder: StoneBuilder, x: float, has_lamp: bool) -> void:
	for side in SIDES:
		var foot := Vector3(x + _random.randf_range(-0.06, 0.06), 0.0, HALF_DEPTH * side)
		var head := Vector3(x, 2.06, (HALF_DEPTH - 0.08) * side)
		builder.add_rod(Cell.BANNER, foot, head, 0.150, 0.130)
		builder.add_rod(Cell.IRON, head - Vector3.UP * 0.26, head - Vector3.UP * 0.12, 0.158, 0.158)
		builder.add_rod(Cell.BANNER, Vector3(x + 0.55, 2.10, 0.92 * side), Vector3(x + 0.04, 1.45, 0.96 * side), 0.075, 0.075)
		if has_lamp:
			_add_lamp(builder, Vector3(x - 0.24, 1.42, (HALF_DEPTH + 0.17) * side))
	builder.add_rod(Cell.BANNER, Vector3(x, 2.16, -1.20), Vector3(x, 2.13, 1.20), 0.160, 0.150)
	builder.add_rod(Cell.BANNER, Vector3(x - 0.72, 2.26, 0.62), Vector3(x + 0.76, 2.27, 0.58), 0.085, 0.085)
	builder.add_rod(Cell.BANNER, Vector3(x - 0.68, 2.27, -0.60), Vector3(x + 0.70, 2.25, -0.64), 0.085, 0.085)


func _add_lamp(builder: StoneBuilder, place: Vector3) -> void:
	builder.add_rod(Cell.IRON, place + Vector3.UP * 0.17, place + Vector3.UP * 0.34, 0.135, 0.020)
	builder.add_rod(Cell.WAX, place - Vector3.UP * 0.13, place + Vector3.UP * 0.17, 0.085, 0.085, FLAME)
	builder.add_rod(Cell.IRON, place - Vector3.UP * 0.20, place - Vector3.UP * 0.13, 0.120, 0.120)


func _add_seam(builder: StoneBuilder, seam: Vector2, side: float) -> void:
	var turn := Basis.from_euler(Vector3(-0.07 * side, 0.10 * side, 0.05))
	var middle := Vector3(seam.x, seam.y - 0.05, 0.62 * side)
	var size := Vector3(1.75, 1.45, 0.72)
	builder.add_block(middle, size, turn.get_euler() * 180.0 / PI, 0.82, 0.12)
	for card in VEIN_CARDS:
		var place := Vector3(0.44 * (card - 1), 0.18 * sin(card * 2.2 + seam.x), (size.z * 0.5 + 0.012 + 0.004 * card) * side)
		var half := Vector2(0.40, 0.36) * (1.0 - 0.16 * card)
		var corners: Array[Vector3] = []
		for corner in StoneBuilder.CORNERS:
			corners.append(middle + turn * (place + Vector3(corner.x * half.x * side, corner.y * half.y, 0.0)))
		builder.add_card(Cell.CRACK, corners)
		_add_crystals(builder, middle + turn * place, side)


func _add_crystals(builder: StoneBuilder, root: Vector3, side: float) -> void:
	for shard in 2:
		var from := root + Vector3(_random.randf_range(-0.14, 0.14), _random.randf_range(-0.12, 0.10), -0.06 * side)
		var way := Vector3(_random.randf_range(-0.14, 0.14), _random.randf_range(0.02, 0.20), _random.randf_range(0.14, 0.24) * side)
		var width := _random.randf_range(0.035, 0.060)
		builder.add_rod(Cell.WAX, from, from + way, width, width * 0.2, CRYSTAL_COLOR.darkened(0.35 * shard))


func _add_rubble(builder: StoneBuilder) -> void:
	for stone in 9:
		var tall := _random.randf_range(0.16, 0.34)
		var place := Vector3(_random.randf_range(-5.1, 5.1), tall * 0.35, SIDES[stone % 2] * _random.randf_range(0.98, 1.10))
		builder.add_block(place, Vector3(tall * 1.3, tall, tall * 1.1), Vector3(_random.randf_range(-20.0, 20.0), _random.randf_range(0.0, 90.0), 0.0), _random.randf_range(0.8, 1.1), 0.05, 0.7)
