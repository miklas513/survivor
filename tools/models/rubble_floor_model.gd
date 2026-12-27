extends RefCounted

const HALF_SIZE := 4.8
const STONE_COUNT := 16
const SHARD_COUNT := 4

var _stones: Array[Color]
var _shards: Array[Color]
var _debris: Color
var _random := RandomNumberGenerator.new()


func _init(
	random_seed: int, stones: Array[Color], shards: Array[Color], debris: Color
) -> void:
	_stones = stones
	_shards = shards
	_debris = debris
	_random.seed = random_seed


func build(builder: RefCounted) -> void:
	for stone in STONE_COUNT:
		_add_stone(builder, _random_place())
	var vein := _random_place() * 0.7
	for shard in SHARD_COUNT:
		_add_shard(builder, vein + _random_place() * 0.12)
	_add_debris(builder, _random_place())


func _add_stone(builder: RefCounted, place: Vector3) -> void:
	var size := _random.randf_range(0.08, 0.24)
	var radii := Vector3(size * 1.3, size * 0.6, size)
	builder.add_blob(place + Vector3.UP * size * 0.25, radii, _pick(_stones), 5)


func _add_shard(builder: RefCounted, place: Vector3) -> void:
	var height := _random.randf_range(0.2, 0.42)
	var lean := Vector3(_random.randf_range(-25.0, 25.0), 0.0, _random.randf_range(-25.0, 25.0))
	builder.add_cone(place + Vector3.UP * height * 0.45, 0.07, height, _pick(_shards), lean, 4)


func _add_debris(builder: RefCounted, place: Vector3) -> void:
	var turn := Vector3(0.0, _random.randf_range(0.0, 180.0), 0.0)
	builder.add_box(place + Vector3.UP * 0.04, Vector3(0.46, 0.06, 0.07), _debris, turn)


func _pick(colors: Array[Color]) -> Color:
	return colors[_random.randi_range(0, colors.size() - 1)]


func _random_place() -> Vector3:
	return Vector3(_random.randf_range(-HALF_SIZE, HALF_SIZE), 0.0, _random.randf_range(-HALF_SIZE, HALF_SIZE))
