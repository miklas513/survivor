extends RefCounted

const PlantBuilder := preload("res://tools/models/plant_builder.gd")
const STALKS := 9
const LEAVES := 16
const LEAVES_PER_STALK := 3

var _random := RandomNumberGenerator.new()


func build(builder: PlantBuilder) -> void:
	_random.seed = 5
	for leaf in LEAVES:
		_add_leaf(builder, Vector3.ZERO, TAU * leaf / LEAVES, _random.randf_range(0.5, 0.75))
	for stalk in STALKS:
		_add_stalk(builder, TAU * stalk / STALKS)


func _add_stalk(builder: PlantBuilder, angle: float) -> void:
	var way := Vector3(cos(angle), 0.0, sin(angle))
	var root := way * _random.randf_range(0.05, 0.25)
	var tip := root + way * _random.randf_range(0.1, 0.35) + Vector3.UP * _random.randf_range(0.75, 1.15)
	builder.add_tube(PlantBuilder.Cell.STEM, [root, tip], [0.03, 0.018], 4)
	for leaf in LEAVES_PER_STALK:
		_add_leaf(builder, root.lerp(tip, 0.3 + leaf * 0.2), angle + leaf * 2.1, 0.28)
	builder.add_dome(PlantBuilder.Cell.BERRY, tip, Vector3(0.11, 0.15, 0.11), 6, 1.7)


func _add_leaf(builder: PlantBuilder, place: Vector3, angle: float, size: float) -> void:
	var way := Vector3(cos(angle), 0.0, sin(angle))
	var across := Vector3(-way.z, 0.0, way.x) * size * 0.45
	var normal := (Vector3.UP + way * 0.4).normalized()
	builder.add_card(
		PlantBuilder.Cell.LEAVES, place, way * size + Vector3.UP * size * 0.5, across, normal, Vector2(0.9, 1.7)
	)
