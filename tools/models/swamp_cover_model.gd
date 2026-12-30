extends RefCounted

const StoneBuilder := preload("res://tools/models/stone_builder.gd")
const Cell := StoneBuilder.Cell
const HALF_SIZE := 4.6
const HEAPS := 2
const STONES := 4
const REED_GROUPS := 2
const SHORE_GROUPS := 18
const REEDS := 4
const REED_HEIGHT := Vector2(0.46, 0.72)
const REED_SPREAD := 0.42
const SHORE_SPREAD := 0.24
const SHORE_COLOR := Color(1.25, 1.16, 0.86)
const REED_COLOR := Color(0.86, 0.84, 0.72)
const GRAVE_VARIANTS: Array[int] = [1, 3]
const CROSS_VARIANTS: Array[int] = [2, 3]
const SLAB_VARIANT := 4
const BONE_VARIANT := 2
const LOG_VARIANT := 1
const LOGS := 7

var _random := RandomNumberGenerator.new()
var _variant := 1


func _init(variant: int) -> void:
	_variant = variant
	_random.seed = 410 + variant


func build(builder: StoneBuilder) -> void:
	for heap in HEAPS:
		_add_heap(builder, _spot())
	for group in REED_GROUPS:
		_add_reeds(builder, _spot(), REED_SPREAD, REED_COLOR)
	builder.grows_at_shore = true
	for group in SHORE_GROUPS:
		_add_reeds(builder, _spot(), SHORE_SPREAD, SHORE_COLOR)
	builder.grows_at_shore = false
	if _variant in GRAVE_VARIANTS:
		_add_graves(builder, _spot() * 0.6)
	if _variant in CROSS_VARIANTS:
		_add_cross(builder, _spot() * 0.7)
	if _variant == SLAB_VARIANT:
		builder.add_flat_card(Cell.CARPET, _spot() * 0.6 + Vector3.UP * 0.05, Vector2.ONE * 1.35, _random.randf_range(0.0, 360.0))
	if _variant == BONE_VARIANT:
		builder.add_flat_card(Cell.BONES, _spot() + Vector3.UP * 0.03, Vector2.ONE * 1.05, _random.randf_range(0.0, 360.0))
	if _variant == LOG_VARIANT:
		_add_logs(builder, _spot() * 0.6)


func _spot() -> Vector3:
	return Vector3(_random.randf_range(-HALF_SIZE, HALF_SIZE), 0.0, _random.randf_range(-HALF_SIZE, HALF_SIZE))


func _add_heap(builder: StoneBuilder, middle: Vector3) -> void:
	for stone in STONES:
		var tall := _random.randf_range(0.10, 0.26)
		var place := middle + Vector3(_random.randfn(0.0, 0.40), tall * 0.2, _random.randfn(0.0, 0.32))
		var turn := Vector3(_random.randf_range(-26.0, 26.0), _random.randf_range(0.0, 180.0), _random.randf_range(-22.0, 22.0))
		builder.add_block(place, Vector3(tall * 1.6, tall, tall * 1.1), turn, _random.randf_range(0.45, 0.85), 0.03, 0.68)


func _add_reeds(builder: StoneBuilder, middle: Vector3, spread: float, color: Color) -> void:
	for reed in REEDS:
		var foot := middle + Vector3(_random.randfn(0.0, spread), -0.03, _random.randfn(0.0, spread * 0.8))
		var tall := _random.randf_range(REED_HEIGHT.x, REED_HEIGHT.y)
		var angle := _random.randf_range(0.0, PI)
		var shade := color * _random.randf_range(0.7, 1.05)
		for turn: float in [angle, angle + PI * 0.5]:
			var across := Vector3(cos(turn), 0.0, sin(turn)) * tall * 0.46
			builder.add_tuft(Cell.CRACK, foot, across, Vector3(tall * 0.12, tall, -tall * 0.08), Color(shade, 1.0))


func _add_graves(builder: StoneBuilder, middle: Vector3) -> void:
	var degrees := _random.randf_range(-24.0, 24.0)
	for grave in 3:
		var place := middle + Vector3(1.15 * (grave - 1), 0.14, _random.randf_range(-0.35, 0.35)).rotated(Vector3.UP, deg_to_rad(degrees))
		var tall := _random.randf_range(0.42, 0.62)
		var turn := Vector3(_random.randf_range(-20.0, 8.0), degrees + _random.randf_range(-14.0, 14.0), _random.randf_range(-16.0, 16.0))
		builder.add_block(place, Vector3(0.40, tall, 0.12), turn, _random.randf_range(0.95, 1.25), 0.035, 0.80)


func _add_cross(builder: StoneBuilder, middle: Vector3) -> void:
	var up := Vector3(_random.randf_range(-0.35, 0.35), 1.0, _random.randf_range(-0.25, 0.2)).normalized()
	var across := Vector3(1.0, -up.x, _random.randf_range(-0.4, 0.4)).normalized()
	builder.add_rod(Cell.WAX, middle - up * 0.05, middle + up * 0.68, 0.050, 0.042)
	builder.add_rod(Cell.WAX, middle + up * 0.46 - across * 0.24, middle + up * 0.46 + across * 0.25, 0.040, 0.036)


func _add_logs(builder: StoneBuilder, middle: Vector3) -> void:
	var along := Vector3.RIGHT.rotated(Vector3.UP, _random.randf_range(0.0, PI))
	var across := Vector3(-along.z, 0.0, along.x)
	for log in LOGS:
		if log == 3:
			continue
		var place := middle + along * 0.30 * (log - LOGS * 0.5) + Vector3.UP * _random.randf_range(0.0, 0.07)
		var half := across * _random.randf_range(0.55, 0.80) + along * _random.randf_range(-0.12, 0.12) + Vector3.UP * _random.randf_range(-0.05, 0.05)
		builder.add_rod(Cell.WAX, place - half, place + half, 0.105, 0.090)
