extends RefCounted

const StoneBuilder := preload("res://tools/models/stone_builder.gd")
const Cell := StoneBuilder.Cell
const HALF_SIZE := 4.6
const HEAPS := 3
const STONES := 5
const TUFT_GROUPS := 3
const TUFTS := 4
const TUFT_HEIGHT := Vector2(0.45, 0.70)
const STRAW := Color(0.74, 0.70, 0.66)
const BONE_VARIANTS: Array[int] = [2, 4]
const WHEEL_VARIANT := 3
const STAKE_VARIANT := 1
const STAKES := 5

var _random := RandomNumberGenerator.new()
var _variant := 1


func _init(variant: int) -> void:
	_variant = variant
	_random.seed = 230 + variant


func build(builder: StoneBuilder) -> void:
	for heap in HEAPS:
		_add_heap(builder, _spot())
	for group in TUFT_GROUPS:
		_add_grass(builder, _spot())
	if _variant in BONE_VARIANTS:
		builder.add_flat_card(Cell.BONES, _spot() + Vector3.UP * 0.03, Vector2.ONE * 1.1, _random.randf_range(0.0, 360.0))
	if _variant == WHEEL_VARIANT:
		builder.add_flat_card(Cell.CARPET, _spot() * 0.6 + Vector3.UP * 0.05, Vector2.ONE * 1.35, _random.randf_range(0.0, 360.0))
	if _variant == STAKE_VARIANT:
		_add_stakes(builder, _spot() * 0.6, _random.randf_range(0.0, TAU))


func _spot() -> Vector3:
	return Vector3(_random.randf_range(-HALF_SIZE, HALF_SIZE), 0.0, _random.randf_range(-HALF_SIZE, HALF_SIZE))


func _add_heap(builder: StoneBuilder, middle: Vector3) -> void:
	for stone in STONES:
		var tall := _random.randf_range(0.10, 0.30)
		var place := middle + Vector3(_random.randfn(0.0, 0.40), tall * 0.22, _random.randfn(0.0, 0.32))
		var turn := Vector3(_random.randf_range(-26.0, 26.0), _random.randf_range(0.0, 180.0), _random.randf_range(-22.0, 22.0))
		builder.add_block(place, Vector3(tall * 1.6, tall, tall * 1.1), turn, _random.randf_range(0.7, 1.2), 0.03, 0.68)


func _add_grass(builder: StoneBuilder, middle: Vector3) -> void:
	for tuft in TUFTS:
		var foot := middle + Vector3(_random.randfn(0.0, 0.40), -0.03, _random.randfn(0.0, 0.34))
		var tall := _random.randf_range(TUFT_HEIGHT.x, TUFT_HEIGHT.y)
		var angle := _random.randf_range(0.0, PI)
		for turn: float in [angle, angle + PI * 0.5]:
			var across := Vector3(cos(turn), 0.0, sin(turn)) * tall * 0.62
			builder.add_tuft(Cell.CRACK, foot, across, Vector3(tall * 0.30, tall, -tall * 0.16), STRAW)


func _add_stakes(builder: StoneBuilder, middle: Vector3, angle: float) -> void:
	var along := Vector3(cos(angle), 0.0, sin(angle))
	var across := Vector3(-along.z, 0.0, along.x)
	for stake in STAKES:
		var foot := middle + along * 0.62 * (stake - 2) + across * _random.randf_range(-0.12, 0.12)
		var tall := _random.randf_range(0.30, 0.62)
		builder.add_rod(Cell.WAX, foot, foot + across * tall * 0.55 + Vector3.UP * tall, 0.055, 0.012)
	builder.add_rod(Cell.WAX, middle - along * 1.3 + Vector3.UP * 0.10, middle + along * 1.1 + Vector3.UP * 0.16, 0.045, 0.040)
