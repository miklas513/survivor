extends RefCounted

const PlantBuilder := preload("res://tools/models/plant_builder.gd")
const LENGTH := 4.7
const STEMS := 15
const CLUSTERS := 58
const BERRY_GROUPS := 9

var _random := RandomNumberGenerator.new()


func build(builder: PlantBuilder) -> void:
	_random.seed = 21
	for stem in STEMS:
		_add_stem(builder, LENGTH * ((stem + 0.5) / STEMS - 0.5))
	for cluster in CLUSTERS:
		_add_cluster(builder, LENGTH * ((cluster + 0.5) / CLUSTERS - 0.5), cluster % 4)
	for group in BERRY_GROUPS:
		_add_berries(builder, LENGTH * ((group + 0.5) / BERRY_GROUPS - 0.5))


func _add_stem(builder: PlantBuilder, x: float) -> void:
	var side := 1.0 if _random.randf() < 0.5 else -1.0
	var tall := _random.randf_range(0.95, 1.5)
	var lean := _random.randf_range(0.5, 1.1) * (1.0 if _random.randf() < 0.5 else -1.0)
	var points: Array[Vector3] = [
		Vector3(x, -0.05, -0.32 * side), Vector3(x + lean * 0.25, tall * 0.75, -0.16 * side),
		Vector3(x + lean * 0.6, tall, 0.14 * side), Vector3(x + lean, tall * 0.62, 0.48 * side)
	]
	builder.add_tube(PlantBuilder.Cell.BARK, points, [0.07, 0.055, 0.04, 0.014], 4)
	for thorn in 6:
		var share := (thorn + 0.6) / 6.0 * 3.0
		var piece := mini(int(share), 2)
		var root := points[piece].lerp(points[piece + 1], share - piece)
		var way := Vector3(_random.randf_range(-1, 1), _random.randf_range(0.2, 1), _random.randf_range(-1, 1)).normalized()
		builder.add_tube(PlantBuilder.Cell.STEM, [root, root + way * 0.17], [0.024, 0.002], 3)


func _add_cluster(builder: PlantBuilder, x: float, level: int) -> void:
	var height := 0.22 + 0.27 * level + _random.randf_range(-0.08, 0.08)
	var side := _random.randf_range(-1.0, 1.0)
	var place := Vector3(x, height, side * lerpf(0.5, 0.18, level / 3.0))
	var normal := Vector3(_random.randf_range(-0.4, 0.4), 0.9, side * 0.8).normalized()
	var turn := _random.randf() * TAU
	var across := normal.cross(Vector3(cos(turn), 0.1, sin(turn)).normalized()).normalized() * _random.randf_range(0.6, 0.85)
	var along := normal.cross(across)
	builder.add_card(PlantBuilder.Cell.BRAMBLE, place - along * 0.5, along, across, normal, Vector2.ONE * lerpf(0.55, 1.45, level / 3.0))


func _add_berries(builder: PlantBuilder, x: float) -> void:
	for berry in 3:
		var place := Vector3(x + _random.randf_range(-0.14, 0.14), _random.randf_range(0.6, 1.12), _random.randf_range(-0.34, 0.42))
		builder.add_dome(PlantBuilder.Cell.BERRY, place, Vector3.ONE * 0.052, 5, 1.3)
