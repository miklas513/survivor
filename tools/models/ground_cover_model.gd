extends RefCounted

const HALF_SIZE := 4.8
const GRASS: Array[Color] = [Color(0.26, 0.44, 0.27), Color(0.22, 0.39, 0.26), Color(0.33, 0.49, 0.28)]
const PETALS: Array[Color] = [Color(0.85, 0.84, 0.78), Color(0.85, 0.62, 0.68)]
const PEBBLE := Color(0.38, 0.41, 0.43)
const STEM := Color(0.86, 0.82, 0.7)
const MUSHROOM_CAP := Color(0.78, 0.25, 0.2)
const TUFT_COUNT := 22
const FLOWER_COUNT := 5
const PEBBLE_COUNT := 5
const MUSHROOM_CHANCE := 0.5

var _random := RandomNumberGenerator.new()


func _init(random_seed: int) -> void:
	_random.seed = random_seed


func build(builder: RefCounted) -> void:
	for tuft in TUFT_COUNT:
		_add_tuft(builder, _random_place())
	var meadow := _random_place() * 0.6
	for flower in FLOWER_COUNT:
		_add_flower(builder, meadow + _random_place() * 0.25)
	for pebble in PEBBLE_COUNT:
		_add_pebble(builder, _random_place())
	if _random.randf() < MUSHROOM_CHANCE:
		var ring := _random_place() * 0.8
		for mushroom in 3:
			_add_mushroom(builder, ring + _random_place() * 0.08)


func _add_tuft(builder: RefCounted, place: Vector3) -> void:
	var color := _pick(GRASS)
	for blade in 4:
		var height := _random.randf_range(0.18, 0.36)
		var lean := Vector3(_random.randf_range(-28.0, 28.0), 0.0, _random.randf_range(-28.0, 28.0))
		var offset := Vector3(_random.randf_range(-0.12, 0.12), height * 0.45, _random.randf_range(-0.12, 0.12))
		builder.add_cone(place + offset, 0.05, height, color, lean, 3)


func _add_flower(builder: RefCounted, place: Vector3) -> void:
	builder.add_cone(place + Vector3.UP * 0.12, 0.025, 0.26, GRASS[1], Vector3.ZERO, 3)
	builder.add_blob(place + Vector3.UP * 0.25, Vector3(0.09, 0.05, 0.09), _pick(PETALS), 5)


func _add_pebble(builder: RefCounted, place: Vector3) -> void:
	var size := _random.randf_range(0.07, 0.17)
	builder.add_blob(place + Vector3.UP * size * 0.3, Vector3(size * 1.3, size * 0.7, size), PEBBLE, 5)


func _add_mushroom(builder: RefCounted, place: Vector3) -> void:
	builder.add_box(place + Vector3.UP * 0.08, Vector3(0.07, 0.16, 0.07), STEM)
	builder.add_blob(place + Vector3.UP * 0.19, Vector3(0.14, 0.08, 0.14), MUSHROOM_CAP, 6)


func _pick(colors: Array[Color]) -> Color:
	return colors[_random.randi_range(0, colors.size() - 1)]


func _random_place() -> Vector3:
	return Vector3(_random.randf_range(-HALF_SIZE, HALF_SIZE), 0.0, _random.randf_range(-HALF_SIZE, HALF_SIZE))
