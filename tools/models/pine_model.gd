extends RefCounted

const PlantBuilder := preload("res://tools/models/plant_builder.gd")
const HEIGHT := 4.1
const FIRST_TIER := 0.62
const TIERS := 13
const WIDEST := 1.42

var _random := RandomNumberGenerator.new()


func build(builder: PlantBuilder) -> void:
	_random.seed = 12
	builder.add_tube(PlantBuilder.Cell.BARK, [Vector3(0, -0.05, 0), Vector3(0, 0.3, 0), Vector3(0.03, 1.2, 0), Vector3(0, HEIGHT * 0.9, 0)], [0.34, 0.2, 0.16, 0.03], 7)
	for root in 5:
		var angle := TAU * root / 5.0 + 0.3
		var way := Vector3(cos(angle), 0.0, sin(angle))
		builder.add_tube(PlantBuilder.Cell.BARK, [way * 0.12 + Vector3.UP * 0.24, way * 0.42 + Vector3.UP * 0.06, way * 0.74 + Vector3.DOWN * 0.04], [0.1, 0.07, 0.03], 4)
	for tier in TIERS:
		_add_tier(builder, tier)
	builder.add_card(PlantBuilder.Cell.SPRUCE, Vector3(0, HEIGHT - 0.5, 0), Vector3.UP * 0.62, Vector3.RIGHT * 0.34, Vector3.UP, Vector2(1.2, 1.7))
	builder.add_card(PlantBuilder.Cell.SPRUCE, Vector3(0, HEIGHT - 0.5, 0), Vector3.UP * 0.62, Vector3.BACK * 0.34, Vector3.UP, Vector2(1.2, 1.7))


func _add_tier(builder: PlantBuilder, tier: int) -> void:
	var share := float(tier) / (TIERS - 1)
	var height := lerpf(FIRST_TIER, HEIGHT - 0.42, pow(share, 0.92))
	var reach := lerpf(WIDEST, 0.32, pow(share, 0.85))
	var branches := 8 - roundi(share * 4.0)
	for branch in branches:
		var angle := TAU * (branch + 0.5 * (tier % 2) + _random.randf_range(-0.22, 0.22)) / branches
		var way := Vector3(cos(angle), 0.0, sin(angle))
		var length := reach * _random.randf_range(0.82, 1.12)
		var across := Vector3(-way.z, _random.randf_range(-0.25, 0.25), way.x) * length * 0.78
		var normal := (way * 0.55 + Vector3.UP).normalized()
		var root := Vector3(0.0, height + 0.12, 0.0) + way * 0.04
		var shades := Vector2(0.38, 1.05) * lerpf(0.72, 1.35, share)
		builder.add_card(PlantBuilder.Cell.SPRUCE, root, way * length + Vector3.UP * 0.1 * length, across, normal, shades, length * 0.5, 2)
