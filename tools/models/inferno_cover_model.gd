extends RefCounted

const StoneBuilder := preload("res://tools/models/stone_builder.gd")
const Cell := StoneBuilder.Cell
const HALF_SIZE := 4.5
const EDGE := 5.1
const HEAPS := 4
const STONES := 6
const BARRICADE_VARIANT := 1
const GRAVE_VARIANT := 2
const WHEEL_VARIANT := 3
const LADDER_VARIANT := 4
const WOOD := Color(1.0, 1.0, 1.0)
const IRON := Color(0.95, 0.92, 0.90)
const RUNGS := 6

var _random := RandomNumberGenerator.new()
var _variant := 1


func _init(variant: int) -> void:
	_variant = variant
	_random.seed = 660 + variant


func build(builder: StoneBuilder) -> void:
	for heap in HEAPS:
		_add_heap(builder, _spot())
	_add_beams(builder, _edge_spot())
	_add_spear(builder, _edge_spot())
	match _variant:
		BARRICADE_VARIANT:
			_add_barricade(builder, _edge_spot())
		GRAVE_VARIANT:
			for pile in 3:
				builder.add_flat_card(Cell.BONES, _spot() * 0.8 + Vector3.UP * 0.035, Vector2.ONE * _random.randf_range(0.9, 1.25), _random.randf_range(0.0, 360.0))
			_add_standard(builder, _edge_spot())
		WHEEL_VARIANT:
			_add_wheel(builder, _edge_spot())
			builder.add_flat_card(Cell.BONES, _spot() + Vector3.UP * 0.035, Vector2.ONE, _random.randf_range(0.0, 360.0))
		LADDER_VARIANT:
			_add_ladder(builder, _edge_spot())


func _spot() -> Vector3:
	return Vector3(_random.randf_range(-HALF_SIZE, HALF_SIZE), 0.0, _random.randf_range(-HALF_SIZE, HALF_SIZE))


func _edge_spot() -> Vector3:
	var side := Vector2.RIGHT.rotated(TAU * _random.randi_range(0, 3) / 4.0 + PI * 0.25) * EDGE
	return Vector3(side.x + _random.randf_range(-0.7, 0.7), 0.0, side.y + _random.randf_range(-0.7, 0.7))


func _add_heap(builder: StoneBuilder, middle: Vector3) -> void:
	for stone in STONES:
		var tall := _random.randf_range(0.07, 0.30)
		var place := middle + Vector3(_random.randfn(0.0, 0.46), tall * 0.22, _random.randfn(0.0, 0.36))
		var turn := Vector3(_random.randf_range(-26.0, 26.0), _random.randf_range(0.0, 180.0), _random.randf_range(-22.0, 22.0))
		builder.add_block(place, Vector3(tall * 1.4, tall, tall * 1.1), turn, _random.randf_range(0.28, 0.62), 0.03, 0.68)


func _add_beams(builder: StoneBuilder, middle: Vector3) -> void:
	for beam in 3:
		var angle := _random.randf_range(0.0, TAU)
		var way := Vector3(cos(angle), 0.0, sin(angle)) * _random.randf_range(0.5, 1.0)
		var start := middle + Vector3(_random.randf_range(-0.3, 0.3), 0.07, _random.randf_range(-0.3, 0.3))
		builder.add_rod(Cell.WAX, start - way, start + way + Vector3.UP * 0.12 * beam, 0.075, 0.045, WOOD)


func _add_spear(builder: StoneBuilder, middle: Vector3) -> void:
	var lean := Vector3(_random.randf_range(-0.7, 0.7), 0.58, _random.randf_range(-0.5, 0.5))
	builder.add_rod(Cell.WAX, middle - lean * 0.1, middle + lean, 0.026, 0.022, WOOD)
	builder.add_rod(Cell.IRON, middle + lean, middle + lean * 1.22, 0.052, 0.004, IRON)


func _add_barricade(builder: StoneBuilder, middle: Vector3) -> void:
	var turn := Basis(Vector3.UP, _random.randf_range(0.0, PI))
	builder.add_rod(Cell.WAX, middle + turn * Vector3(-1.3, 0.34, 0.0), middle + turn * Vector3(1.2, 0.26, 0.1), 0.095, 0.080, WOOD)
	for stake in 5:
		var along := -1.1 + 0.55 * stake
		for side: float in [-1.0, 1.0]:
			if (stake * 2 + int(side)) % 5 == 0:
				continue
			var foot := middle + turn * Vector3(along, 0.0, -0.42 * side)
			var tip := middle + turn * Vector3(along + 0.10 * side, 0.68, 0.36 * side)
			builder.add_rod(Cell.WAX, foot, tip, 0.055, 0.008, WOOD)


func _add_standard(builder: StoneBuilder, middle: Vector3) -> void:
	var turn := Basis(Vector3.UP, _random.randf_range(0.0, TAU))
	builder.add_rod(Cell.WAX, middle + turn * Vector3(-1.2, 0.06, 0.0), middle + turn * Vector3(1.1, 0.22, 0.0), 0.040, 0.034, WOOD)
	builder.add_flat_card(Cell.BANNER, middle + turn * Vector3(0.62, 0.10, 0.52), Vector2(0.62, 1.15), rad_to_deg(turn.get_euler().y) + 8.0)


func _add_wheel(builder: StoneBuilder, middle: Vector3) -> void:
	var turn := Basis.from_euler(Vector3(deg_to_rad(17.0), _random.randf_range(-0.6, 0.6), deg_to_rad(6.0)))
	var corners: Array[Vector3] = []
	for corner: Vector2 in [Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		corners.append(middle + Vector3.UP * 0.24 + turn * Vector3(corner.x, 0.0, corner.y) * 0.86)
	builder.add_card(Cell.CARPET, corners)
	builder.add_rod(Cell.WAX, middle + Vector3.UP * 0.24 - turn * Vector3(0.0, 0.18, 0.0), middle + Vector3.UP * 0.24 + turn * Vector3(0.0, 0.22, 0.0), 0.13, 0.10, WOOD)
	builder.add_rod(Cell.WAX, middle + Vector3(-1.5, 0.06, 0.5), middle + Vector3(1.1, 0.16, 0.95), 0.085, 0.070, WOOD)


func _add_ladder(builder: StoneBuilder, middle: Vector3) -> void:
	var turn := Basis(Vector3.UP, _random.randf_range(0.0, PI))
	for side: float in [-1.0, 1.0]:
		var long := 1.5 if side > 0.0 else 1.1
		builder.add_rod(Cell.WAX, middle + turn * Vector3(-1.4, 0.05, 0.30 * side), middle + turn * Vector3(long, 0.17, 0.30 * side), 0.046, 0.040, WOOD)
	for rung in RUNGS:
		if rung == 3:
			continue
		var along := -1.2 + 0.42 * rung
		builder.add_rod(Cell.WAX, middle + turn * Vector3(along, 0.07 + 0.018 * rung, -0.34), middle + turn * Vector3(along + 0.04, 0.07 + 0.018 * rung, 0.34), 0.030, 0.030, WOOD)
