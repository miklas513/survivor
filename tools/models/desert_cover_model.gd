extends RefCounted

const StoneBuilder := preload("res://tools/models/stone_builder.gd")
const Cell := StoneBuilder.Cell
const HALF_SIZE := 4.6
const HEAPS := 3
const STONES := 5
const TUFTS := 5
const TUFT_COLOR := Color(0.92, 0.88, 0.80)
const TOMB_VARIANT := 1
const BONE_VARIANT := 2
const DRUM_VARIANT := 3
const STEP_VARIANT := 4
const TOMB := Vector3(2.0, 0.34, 0.92)

var _random := RandomNumberGenerator.new()
var _variant := 1


func _init(variant: int) -> void:
	_variant = variant
	_random.seed = 520 + variant


func build(builder: StoneBuilder) -> void:
	for heap in HEAPS:
		_add_heap(builder, _spot())
	for tuft in TUFTS:
		_add_tuft(builder, _spot())
	match _variant:
		TOMB_VARIANT:
			_add_tomb(builder, _spot() * 0.5)
		BONE_VARIANT:
			for pile in 2:
				builder.add_flat_card(Cell.BONES, _spot() + Vector3.UP * 0.035, Vector2.ONE * 1.15, _random.randf_range(0.0, 360.0))
		DRUM_VARIANT:
			_add_fallen_stele(builder, _spot() * 0.6)
		STEP_VARIANT:
			_add_steps(builder, _spot() * 0.6)


func _spot() -> Vector3:
	return Vector3(_random.randf_range(-HALF_SIZE, HALF_SIZE), 0.0, _random.randf_range(-HALF_SIZE, HALF_SIZE))


func _add_heap(builder: StoneBuilder, middle: Vector3) -> void:
	for stone in STONES:
		var tall := _random.randf_range(0.08, 0.26)
		var place := middle + Vector3(_random.randfn(0.0, 0.42), tall * 0.2, _random.randfn(0.0, 0.34))
		var turn := Vector3(_random.randf_range(-24.0, 24.0), _random.randf_range(0.0, 180.0), _random.randf_range(-20.0, 20.0))
		builder.add_block(place, Vector3(tall * 1.6, tall, tall * 1.2), turn, _random.randf_range(0.65, 1.05), 0.03, 0.72)


func _add_tuft(builder: StoneBuilder, middle: Vector3) -> void:
	var tall := _random.randf_range(0.34, 0.58)
	var angle := _random.randf_range(0.0, PI)
	for turn: float in [angle, angle + PI * 0.5]:
		var across := Vector3(cos(turn), 0.0, sin(turn)) * tall * 0.62
		builder.add_tuft(Cell.CRACK, middle - Vector3.UP * 0.02, across, Vector3(0.0, tall, 0.0), TUFT_COLOR * _random.randf_range(0.7, 1.1))


func _add_tomb(builder: StoneBuilder, middle: Vector3) -> void:
	var degrees := _random.randf_range(0.0, 180.0)
	var turn := Basis(Vector3.UP, deg_to_rad(degrees))
	for side: float in [-1.0, 1.0]:
		builder.add_block(middle + turn * Vector3(0.0, 0.13, TOMB.z * 0.5 * side), Vector3(TOMB.x, TOMB.y, 0.13), Vector3(3.0 * side, degrees, 1.5), 0.95, 0.03)
		builder.add_block(middle + turn * Vector3(TOMB.x * 0.5 * side, 0.11, 0.0), Vector3(0.13, TOMB.y * 0.9, TOMB.z), Vector3(0.0, degrees, 2.0 * side), 0.85, 0.03)
	builder.add_flat_card(Cell.IRON, middle + Vector3.UP * 0.045, Vector2(TOMB.x, TOMB.z) * 0.98, degrees, Color(0.035, 0.030, 0.030))
	builder.add_flat_card(Cell.BONES, middle + Vector3.UP * 0.075, Vector2.ONE * 0.86, degrees + 20.0)
	_add_lid(builder, middle + turn * Vector3(0.42, 0.24, 0.72), Vector3(1.10, 0.11, 0.86), Vector3(27.0, degrees + 9.0, 4.0))
	_add_lid(builder, middle + turn * Vector3(-0.62, 0.36, 0.16), Vector3(0.84, 0.11, 0.98), Vector3(-3.0, degrees - 14.0, 6.0))
	builder.add_block(middle + turn * Vector3(1.32, 0.05, 0.98), Vector3(0.40, 0.11, 0.32), Vector3(5.0, degrees + 40.0, 8.0), 0.9, 0.03)


func _add_lid(builder: StoneBuilder, middle: Vector3, size: Vector3, turn: Vector3) -> void:
	builder.add_block(middle, size, turn, 1.1, 0.03)
	var frame := Basis.from_euler(turn * PI / 180.0)
	var corners: Array[Vector3] = []
	for corner: Vector2 in [Vector2(-1, -1), Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1)]:
		corners.append(middle + frame * Vector3(corner.x * size.x * 0.44, size.y * 0.5 + 0.010, corner.y * size.z * 0.38))
	builder.add_card(Cell.BANNER, corners, Color.WHITE * 1.1, 0.0, size.x / 2.0)


func _add_fallen_stele(builder: StoneBuilder, middle: Vector3) -> void:
	var degrees := _random.randf_range(0.0, 360.0)
	var turn := Basis(Vector3.UP, deg_to_rad(degrees))
	builder.add_block(middle + Vector3.UP * 0.08, Vector3(0.86, 0.26, 1.70), Vector3(3.0, degrees, 2.0), 0.95, 0.04)
	var top := turn * Basis.from_euler(Vector3(3.0, 0.0, 2.0) * PI / 180.0)
	var corners: Array[Vector3] = []
	for corner: Vector2 in [Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		corners.append(middle + Vector3.UP * 0.08 + top * Vector3(corner.x * 0.34, 0.140, corner.y * 0.74))
	builder.add_card(Cell.BANNER, corners)
	builder.add_block(middle + turn * Vector3(0.10, 0.06, -1.24), Vector3(0.78, 0.24, 0.52), Vector3(-7.0, degrees + 17.0, 4.0), 0.9, 0.05)


func _add_steps(builder: StoneBuilder, middle: Vector3) -> void:
	var degrees := _random.randf_range(0.0, 90.0)
	var turn := Basis(Vector3.UP, deg_to_rad(degrees))
	for slab in 6:
		var place := Vector3((slab % 3 - 1) * 0.92, 0.02 + 0.015 * (slab % 2), (slab / 3 - 0.5) * 0.92)
		var tilt := Vector3(_random.randf_range(-4.0, 4.0), degrees + _random.randf_range(-7.0, 7.0), _random.randf_range(-4.0, 4.0))
		if slab != 4:
			builder.add_block(middle + turn * place, Vector3(0.84, 0.14, 0.84), tilt, _random.randf_range(0.7, 1.05), 0.03)
