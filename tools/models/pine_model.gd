extends RefCounted

const TRUNK := Color(0.42, 0.27, 0.18)
const TIERS: Array[Color] = [
	Color(0.13, 0.36, 0.28), Color(0.17, 0.44, 0.31), Color(0.22, 0.52, 0.34), Color(0.3, 0.6, 0.37)
]


func build(builder: RefCounted) -> void:
	builder.add_tapered_box(Vector3(0.0, 0.45, 0.0), Vector3(0.42, 0.9, 0.42), 0.7, TRUNK)
	for tier in TIERS.size():
		var center := Vector3(0.05 * (tier % 2), 1.25 + 0.68 * tier, 0.04 * (tier % 3))
		var turn := Vector3(3.0 * (tier % 2), 25.0 * tier, -3.0 * (tier % 3))
		builder.add_cone(center, 1.3 - 0.27 * tier, 1.15, TIERS[tier], turn, 7)
