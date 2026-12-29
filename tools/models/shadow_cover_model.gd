extends RefCounted

const StoneBuilder := preload("res://tools/models/stone_builder.gd")
const Cell := StoneBuilder.Cell
const HALF_SIZE := 4.6
const SHARD_GROUPS := 4
const SHARDS := 6
const BONES := 3
const CIRCLE_VARIANT := 2

var _random := RandomNumberGenerator.new()
var _variant := 1


func _init(variant: int) -> void:
	_variant = variant
	_random.seed = 70 + variant


func build(builder: StoneBuilder) -> void:
	for group in SHARD_GROUPS:
		_add_shards(builder, _spot())
	for pile in BONES:
		builder.add_flat_card(Cell.BONES, _spot() + Vector3.UP * 0.03, Vector2.ONE * _random.randf_range(0.8, 1.15), _random.randf_range(0.0, 360.0))
	if _variant == CIRCLE_VARIANT:
		builder.add_flat_card(Cell.CARPET, _spot() * 0.4 + Vector3.UP * 0.02, Vector2.ONE * 4.4, _random.randf_range(0.0, 90.0))


func _spot() -> Vector3:
	return Vector3(_random.randf_range(-HALF_SIZE, HALF_SIZE), 0.0, _random.randf_range(-HALF_SIZE, HALF_SIZE))


func _add_shards(builder: StoneBuilder, middle: Vector3) -> void:
	var lean := _random.randf_range(0.0, 360.0)
	for shard in SHARDS:
		var place := middle + Vector3(_random.randfn(0.0, 0.45), 0.0, _random.randfn(0.0, 0.35))
		var tall := _random.randf_range(0.16, 0.42)
		var size := Vector3(tall * 0.9, tall, tall * 0.28)
		var turn := Vector3(_random.randf_range(28.0, 52.0), lean + _random.randf_range(-25.0, 25.0), _random.randf_range(-14.0, 14.0))
		builder.add_block(place + Vector3.UP * tall * 0.22, size, turn, _random.randf_range(0.8, 1.5), 0.012, 0.55)
