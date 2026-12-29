extends RefCounted

const PlantBuilder := preload("res://tools/models/plant_builder.gd")
const CROWNS: Array[Vector4] = [
	Vector4(0.05, 2.65, 0.0, 0.78), Vector4(0.82, 2.25, 0.25, 0.6), Vector4(-0.78, 2.3, -0.12, 0.62),
	Vector4(0.15, 2.3, -0.78, 0.55), Vector4(-0.2, 2.2, 0.78, 0.55)
]
const CLUSTERS_PER_CROWN := 15
const GOLDEN_ANGLE := 2.399963

var _random := RandomNumberGenerator.new()


func build(builder: PlantBuilder) -> void:
	_random.seed = 5
	var bark := PlantBuilder.Cell.BARK
	builder.add_tube(bark, [Vector3(0, -0.05, 0), Vector3(0.02, 0.35, 0), Vector3(-0.06, 0.95, 0.04), Vector3(0.05, 1.55, 0.0)], [0.46, 0.28, 0.23, 0.2], 8)
	for root in 6:
		var angle := TAU * root / 6.0 + 0.4
		var way := Vector3(cos(angle), 0.0, sin(angle))
		builder.add_tube(bark, [way * 0.16 + Vector3.UP * 0.34, way * 0.52 + Vector3.UP * 0.08, way * 0.95 + Vector3.DOWN * 0.05], [0.13, 0.09, 0.03], 4)
	for crown in CROWNS:
		var center := Vector3(crown.x, crown.y, crown.z)
		var bend := Vector3(center.x * 0.55, 1.75, center.z * 0.55)
		builder.add_tube(bark, [Vector3(0.03, 1.4, 0.0), bend, center], [0.16, 0.1, 0.03], 5)
		_add_crown(builder, center, crown.w)


func _add_crown(builder: PlantBuilder, center: Vector3, radius: float) -> void:
	for cluster in CLUSTERS_PER_CROWN:
		var up := 1.0 - 1.55 * (cluster + 0.5) / CLUSTERS_PER_CROWN
		var flat_part := sqrt(1.0 - up * up)
		var way := Vector3(cos(cluster * GOLDEN_ANGLE) * flat_part, up, sin(cluster * GOLDEN_ANGLE) * flat_part)
		var size := radius * _random.randf_range(1.0, 1.35)
		var tilt := (way + Vector3(_random.randf_range(-0.5, 0.5), 0.35, _random.randf_range(-0.5, 0.5))).normalized()
		var across := tilt.cross(Vector3(_random.randf(), 0.3, _random.randf()).normalized()).normalized() * size
		var along := tilt.cross(across).normalized() * size
		var place := center + way * Vector3(radius, radius * 0.72, radius) * 0.72
		var shade := lerpf(0.42, 1.3, clampf(up * 0.5 + 0.5, 0.0, 1.0))
		builder.add_card(PlantBuilder.Cell.LEAVES, place - along * 0.5, along, across, (way + Vector3.UP * 0.7).normalized(), Vector2.ONE * shade)
