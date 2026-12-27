extends RefCounted

const LAVA := Color(1.0, 0.42, 0.06)
const HOT_LAVA := Color(1.0, 0.72, 0.18)
const RIM := Color(0.24, 0.19, 0.21)
const DARK_RIM := Color(0.17, 0.13, 0.16)
const RIM_STONES := 11
const POOL_RADIUS := 1.25


func build(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 0.06, 0.0), Vector3(POOL_RADIUS, 0.1, POOL_RADIUS), LAVA, 11)
	builder.add_blob(Vector3(0.18, 0.13, -0.1), Vector3(0.62, 0.07, 0.5), HOT_LAVA, 8)
	for stone in RIM_STONES:
		var angle := TAU * stone / RIM_STONES
		var size := 0.3 + 0.1 * (stone % 3)
		var place := Vector3(cos(angle), 0.0, sin(angle)) * POOL_RADIUS + Vector3.UP * 0.12
		builder.add_blob(place, Vector3(size, size * 0.9, size), RIM if stone % 2 == 0 else DARK_RIM, 6)
	builder.add_cone(Vector3(-0.35, 0.42, 0.25), 0.1, 0.6, HOT_LAVA, Vector3(6.0, 0.0, 8.0), 5)
	builder.add_cone(Vector3(0.4, 0.36, 0.2), 0.08, 0.46, LAVA, Vector3(-8.0, 0.0, -6.0), 5)
