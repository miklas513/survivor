extends RefCounted

const PlantBuilder := preload("res://tools/models/plant_builder.gd")
const HALF_SIZE := 4.8
const TUFTS := 54
const THICKETS := 5
const DRY_TUFTS := 12
const TALL_TUFTS := 14
const FERNS := 10
const HIGH_FERNS := 4
const STUMPS := 1
const BRANCHES := 2
const BUSHES := 4
const BUSH_LEAVES := 7
const ROOTS := 3
const PEBBLES := 7
const TWIGS := 5
const MUSHROOM_RINGS := 2

var _random := RandomNumberGenerator.new()


func _init(random_seed: int) -> void:
	_random.seed = random_seed


func build(builder: PlantBuilder) -> void:
	var thickets: Array[Vector3] = []
	for thicket in THICKETS:
		thickets.append(_random_place() * 0.85)
	for tuft in TUFTS:
		var place := thickets[tuft % THICKETS] + _random_place() * 0.17 if tuft % 6 > 0 else _random_place()
		_add_tuft(builder, place, PlantBuilder.Cell.GRASS)
	for tuft in DRY_TUFTS:
		_add_tuft(builder, _random_place(), PlantBuilder.Cell.DRY_GRASS)
	for fern in FERNS:
		_add_fern(builder, thickets[fern % THICKETS] + _random_place() * 0.2)
	for tuft in TALL_TUFTS:
		_add_tall_tuft(builder, thickets[tuft % THICKETS] + _random_place() * 0.14)
	for fern in HIGH_FERNS:
		_add_high_fern(builder, thickets[fern % THICKETS] + _random_place() * 0.16)
	for stump in STUMPS:
		_add_stump(builder, _random_place() * 0.85)
	for branch in BRANCHES:
		_add_fallen_branch(builder, _random_place() * 0.75)
	for bush in BUSHES:
		_add_bush(builder, thickets[bush % THICKETS] + _random_place() * 0.12)
	for root in ROOTS:
		_add_root(builder, _random_place() * 0.8)
	for pebble in PEBBLES:
		var size := _random.randf_range(0.06, 0.17)
		builder.add_dome(PlantBuilder.Cell.STONE, _random_place(), Vector3(size * 1.4, size * 0.8, size), 6)
	for twig in TWIGS:
		_add_twig(builder, _random_place())
	for ring in MUSHROOM_RINGS:
		var center := _random_place() * 0.9
		for mushroom in 3:
			_add_mushroom(builder, center + _random_place() * 0.05)


func _add_tuft(builder: PlantBuilder, place: Vector3, cell: PlantBuilder.Cell) -> void:
	var size := _random.randf_range(0.26, 0.46)
	var turn := _random.randf() * PI
	for card in 2:
		var angle := turn + card * PI * 0.5
		var across := Vector3(cos(angle), 0.0, sin(angle)) * size * 1.25
		var lean := Vector3(-sin(angle), 0.0, cos(angle)) * size * 0.25
		builder.add_card(cell, place, Vector3.UP * size + lean, across, Vector3.UP, Vector2(0.6, 1.25))


func _add_tall_tuft(builder: PlantBuilder, place: Vector3) -> void:
	var size := _random.randf_range(0.55, 0.72)
	var angle := _random.randf() * PI
	for card in 2:
		var across := Vector3(cos(angle), 0.0, sin(angle)) * size * 0.9
		var lean := Vector3(-sin(angle), 0.0, cos(angle)) * size * 0.35
		builder.add_card(PlantBuilder.Cell.GRASS, place, Vector3.UP * size + lean, across, Vector3.UP, Vector2(0.45, 1.3))
		angle += PI * 0.5


func _add_high_fern(builder: PlantBuilder, place: Vector3) -> void:
	_add_fronds(builder, place, 8, _random.randf_range(0.80, 0.95))


func _add_stump(builder: PlantBuilder, place: Vector3) -> void:
	var width := _random.randf_range(0.20, 0.30)
	var tall := _random.randf_range(0.20, 0.32)
	builder.add_tube(PlantBuilder.Cell.BARK, [place, place + Vector3.UP * tall * 0.4, place + Vector3.UP * tall], [width * 1.35, width, width * 0.94], 7)
	builder.add_dome(PlantBuilder.Cell.STEM, place + Vector3.UP * tall, Vector3(width * 0.92, 0.03, width * 0.92), 7, 0.5)
	for root in 3:
		var angle := TAU * root / 3.0 + _random.randf()
		var way := Vector3(cos(angle), 0.0, sin(angle))
		builder.add_tube(PlantBuilder.Cell.BARK, [place + way * width * 0.8 + Vector3.UP * tall * 0.3, place + way * width * 2.4], [width * 0.36, 0.02], 4)
	_add_mushroom(builder, place + Vector3(width * 1.3, 0.0, 0.0))


func _add_fallen_branch(builder: PlantBuilder, place: Vector3) -> void:
	var angle := _random.randf() * TAU
	var way := Vector3(cos(angle), 0.0, sin(angle))
	var side := Vector3(-way.z, 0.0, way.x)
	builder.add_tube(PlantBuilder.Cell.BARK, [place - way * 0.9 + Vector3.UP * 0.05, place + Vector3.UP * 0.12, place + way * 0.95 + side * 0.2 + Vector3.UP * 0.07], [0.075, 0.055, 0.018], 5)
	for fork: float in [-1.0, 1.0]:
		var start := place + way * 0.22 * fork + Vector3.UP * 0.10
		var tip := start + (way * 0.45 + side * fork * 0.5) + Vector3.UP * 0.16
		builder.add_tube(PlantBuilder.Cell.BARK, [start, tip], [0.036, 0.010], 4)
		builder.add_card(PlantBuilder.Cell.LEAVES, tip - way * 0.2, way * 0.5, side * 0.5, Vector3.UP, Vector2(0.55, 0.85))


func _add_fern(builder: PlantBuilder, place: Vector3) -> void:
	_add_fronds(builder, place, _random.randi_range(6, 8), _random.randf_range(0.42, 0.66))


func _add_fronds(builder: PlantBuilder, place: Vector3, fronds: int, size: float) -> void:
	for frond in fronds:
		var angle := TAU * (frond + _random.randf_range(-0.2, 0.2)) / fronds
		var way := Vector3(cos(angle), 0.0, sin(angle))
		var across := Vector3(-way.z, 0.0, way.x) * size * 0.46
		var normal := (Vector3.UP + way * 0.4).normalized()
		builder.add_card(PlantBuilder.Cell.FERN, place, way * size + Vector3.UP * size * 0.75, across, normal, Vector2(0.45, 1.3), size * 0.62, 2)


func _add_bush(builder: PlantBuilder, place: Vector3) -> void:
	for leaf in BUSH_LEAVES:
		var angle := TAU * leaf / BUSH_LEAVES + _random.randf_range(-0.3, 0.3)
		var way := Vector3(cos(angle), 0.0, sin(angle))
		var size := _random.randf_range(0.42, 0.62)
		var normal := (Vector3.UP + way * 0.6).normalized()
		var across := Vector3(-way.z, 0.0, way.x) * size
		var along := normal.cross(across)
		var center := place + way * size * 0.42 + Vector3.UP * _random.randf_range(0.16, 0.36)
		builder.add_card(PlantBuilder.Cell.BRAMBLE, center - along * 0.5, along, across, normal, Vector2.ONE * _random.randf_range(0.7, 1.25))


func _add_root(builder: PlantBuilder, place: Vector3) -> void:
	var angle := _random.randf() * TAU
	var way := Vector3(cos(angle), 0.0, sin(angle))
	var side := Vector3(-way.z, 0.0, way.x)
	var points: Array[Vector3] = []
	var radii: Array[float] = []
	for knot in 5:
		var arch := 0.02 if knot % 2 == 0 else 0.07
		points.append(place + way * (knot - 2) * 0.42 + side * _random.randf_range(-0.22, 0.22) + Vector3.UP * arch)
		radii.append(lerpf(0.085, 0.02, knot / 4.0))
	builder.add_tube(PlantBuilder.Cell.BARK, points, radii, 5)


func _add_twig(builder: PlantBuilder, place: Vector3) -> void:
	var angle := _random.randf() * TAU
	var way := Vector3(cos(angle), 0.0, sin(angle)) * _random.randf_range(0.3, 0.65)
	var middle := place + Vector3(way.z, 0.0, -way.x) * 0.14 + Vector3.UP * 0.06
	builder.add_tube(PlantBuilder.Cell.BARK, [place - way + Vector3.UP * 0.02, middle, place + way + Vector3.UP * 0.03], [0.035, 0.028, 0.012], 4)


func _add_mushroom(builder: PlantBuilder, place: Vector3) -> void:
	var tall := _random.randf_range(0.1, 0.2)
	builder.add_tube(PlantBuilder.Cell.STEM, [place, place + Vector3.UP * tall], [0.026, 0.02], 4)
	builder.add_dome(PlantBuilder.Cell.CAP, place + Vector3.UP * tall, Vector3(0.1, 0.065, 0.1), 6, 1.5)


func _random_place() -> Vector3:
	return Vector3(_random.randf_range(-HALF_SIZE, HALF_SIZE), 0.0, _random.randf_range(-HALF_SIZE, HALF_SIZE))
