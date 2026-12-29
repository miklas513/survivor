extends RefCounted

const PlantBuilder := preload("res://tools/models/plant_builder.gd")
const HEIGHT := 4.0
const FIRST_TIER := 0.85
const TIERS := 11
const WIDEST := 1.35
const WIND := Vector3(0.88, 0.0, -0.47)
const LEE_LENGTH := 0.42
const BARE_BRANCHES := 7
const ROOTS := 5

var _random := RandomNumberGenerator.new()


func build(builder: PlantBuilder) -> void:
	_random.seed = 31
	var top := WIND * 0.42 + Vector3.UP * HEIGHT * 0.96
	builder.add_tube(PlantBuilder.Cell.BARK, [Vector3(0, -0.05, 0), Vector3(-0.02, 0.4, 0), WIND * 0.08 + Vector3.UP * 1.6, WIND * 0.22 + Vector3.UP * 2.8, top], [0.32, 0.21, 0.16, 0.10, 0.02], 7)
	for root in ROOTS:
		var angle := TAU * root / ROOTS + 0.3
		var way := Vector3(cos(angle), 0.0, sin(angle))
		builder.add_tube(PlantBuilder.Cell.BARK, [way * 0.12 + Vector3.UP * 0.24, way * 0.42 + Vector3.UP * 0.06, way * 0.74 + Vector3.DOWN * 0.04], [0.1, 0.07, 0.03], 4)
	for tier in TIERS:
		_add_tier(builder, tier)
	for branch in BARE_BRANCHES:
		_add_bare_branch(builder, branch)


func _get_trunk(height: float) -> Vector3:
	var share := height / HEIGHT
	return WIND * 0.42 * share * share + Vector3.UP * height


func _add_tier(builder: PlantBuilder, tier: int) -> void:
	var share := float(tier) / (TIERS - 1)
	var height := lerpf(FIRST_TIER, HEIGHT - 0.40, pow(share, 0.92))
	var reach := lerpf(WIDEST, 0.34, pow(share, 0.85))
	var branches := 8 - roundi(share * 4.0)
	for branch in branches:
		var angle := TAU * (branch + 0.5 * (tier % 2) + _random.randf_range(-0.22, 0.22)) / branches
		var way := Vector3(cos(angle), 0.0, sin(angle))
		var shelter := lerpf(LEE_LENGTH, 1.0, smoothstep(-0.9, 0.4, way.dot(WIND)))
		var length := reach * shelter * _random.randf_range(0.80, 1.15)
		if _random.randf() < 0.12:
			continue
		way = (way + WIND * 0.35).normalized()
		var across := Vector3(-way.z, _random.randf_range(-0.25, 0.25), way.x) * length * 0.74
		var normal := (way * 0.55 + Vector3.UP).normalized()
		var shades := Vector2(0.30, 1.0) * lerpf(0.75, 1.25, share)
		builder.add_card(PlantBuilder.Cell.SPRUCE, _get_trunk(height + 0.12), way * length + Vector3.UP * 0.05 * length, across, normal, shades, length * 0.62, 2)


func _add_bare_branch(builder: PlantBuilder, branch: int) -> void:
	var height := 0.62 + 0.42 * branch
	var angle := branch * 2.4 + 0.6
	var way := Vector3(cos(angle), 0.0, sin(angle)) - WIND * 0.5
	var root := _get_trunk(height)
	var length := 0.80 - 0.07 * branch
	builder.add_tube(PlantBuilder.Cell.BARK, [root, root + way * length * 0.5 + Vector3.UP * 0.02, root + way * length + Vector3.DOWN * 0.10], [0.045, 0.030, 0.008], 3)
