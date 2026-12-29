extends RefCounted

const TIER_COUNT := 4

var _trunk: Color
var _tiers: Array[Color]


func _init(trunk: Color, tiers: Array[Color]) -> void:
	_trunk = trunk
	_tiers = tiers


func build(builder: RefCounted) -> void:
	builder.add_tapered_box(Vector3(0.0, 0.45, 0.0), Vector3(0.42, 0.9, 0.42), 0.7, _trunk)
	for tier in TIER_COUNT:
		var center := Vector3(0.05 * (tier % 2), 1.25 + 0.68 * tier, 0.04 * (tier % 3))
		var turn := Vector3(3.0 * (tier % 2), 25.0 * tier, -3.0 * (tier % 3))
		builder.add_cone(center, 1.3 - 0.27 * tier, 1.15, _tiers[tier % _tiers.size()], turn, 7)
