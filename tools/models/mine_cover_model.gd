extends RefCounted

const StoneBuilder := preload("res://tools/models/stone_builder.gd")
const Cell := StoneBuilder.Cell
const HALF_SIZE := 4.6
const HEAPS := 4
const STONES := 5
const BONE_VARIANT := 2
const TRACK_VARIANTS: Array[int] = [1, 3]
const TRACK_LENGTH := 5.4
const GAUGE := 0.36
const PLANK_COLOR := Color(0.62, 0.64, 0.66)
const RAIL_COLOR := Color(0.20, 0.29, 0.50)

var _random := RandomNumberGenerator.new()
var _variant := 1


func _init(variant: int) -> void:
	_variant = variant
	_random.seed = 150 + variant


func build(builder: StoneBuilder) -> void:
	for heap in HEAPS:
		_add_heap(builder, _spot())
	builder.add_flat_card(Cell.CARPET, _spot() + Vector3.UP * 0.035, Vector2(1.5, 1.9), _random.randf_range(0.0, 360.0), PLANK_COLOR)
	if _variant in TRACK_VARIANTS:
		_add_track(builder, _spot() * 0.4, _random.randf_range(0.0, 180.0))
	if _variant == BONE_VARIANT:
		builder.add_flat_card(Cell.BONES, _spot() + Vector3.UP * 0.03, Vector2.ONE * 1.05, _random.randf_range(0.0, 360.0))


func _spot() -> Vector3:
	return Vector3(_random.randf_range(-HALF_SIZE, HALF_SIZE), 0.0, _random.randf_range(-HALF_SIZE, HALF_SIZE))


func _add_heap(builder: StoneBuilder, middle: Vector3) -> void:
	for stone in STONES:
		var tall := _random.randf_range(0.10, 0.28)
		var place := middle + Vector3(_random.randfn(0.0, 0.35), tall * 0.3, _random.randfn(0.0, 0.30))
		var turn := Vector3(_random.randf_range(-24.0, 24.0), _random.randf_range(0.0, 180.0), _random.randf_range(-20.0, 20.0))
		builder.add_block(place, Vector3(tall * 1.5, tall, tall * 1.2), turn, _random.randf_range(0.55, 1.1), 0.03, 0.72)


func _add_track(builder: StoneBuilder, middle: Vector3, degrees: float) -> void:
	var along := Vector3.RIGHT.rotated(Vector3.UP, deg_to_rad(degrees))
	var across := Vector3(-along.z, 0.0, along.x)
	var sleepers := 9
	for sleeper in sleepers:
		var place := middle + along * TRACK_LENGTH * (sleeper / float(sleepers - 1) - 0.5) + Vector3.UP * 0.035
		var skew := along * _random.randf_range(-0.07, 0.07)
		if sleeper != 6:
			builder.add_rod(Cell.BANNER, place - across * 0.82 - skew, place + across * 0.82 + skew, 0.105, 0.095, PLANK_COLOR)
	for side: float in [-1.0, 1.0]:
		var from := middle - along * TRACK_LENGTH * 0.52 + across * GAUGE * side + Vector3.UP * 0.135
		var to := middle + along * TRACK_LENGTH * (0.52 if side > 0.0 else 0.30) + across * GAUGE * side + Vector3.UP * (0.135 if side > 0.0 else 0.19)
		builder.add_rod(Cell.WAX, from, to, 0.034, 0.034, RAIL_COLOR)
