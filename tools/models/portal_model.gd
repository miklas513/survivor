extends RefCounted

const STONES := 11
const RADIUS := 1.05
const CENTER := Vector3(0.0, 1.35, 0.0)
const ROCK := Color(0.32, 0.26, 0.4)
const DARK_ROCK := Color(0.2, 0.16, 0.28)
const RIFT := Color(0.86, 0.3, 1.0)
const DEEP_RIFT := Color(0.42, 0.12, 0.78)


func build(builder: RefCounted) -> void:
	builder.add_box(Vector3(0.0, 0.1, 0.0), Vector3(1.8, 0.2, 0.9), DARK_ROCK)
	for stone in STONES:
		var angle := TAU * stone / STONES
		var place := CENTER + Vector3(sin(angle), cos(angle), 0.0) * RADIUS
		var color := ROCK if stone % 2 == 0 else DARK_ROCK
		builder.add_box(place, Vector3(0.5, 0.36, 0.44), color, Vector3(0.0, 0.0, -rad_to_deg(angle)))
		if stone % 3 == 0:
			var tip := CENTER + Vector3(sin(angle), cos(angle), 0.0) * (RADIUS + 0.3)
			builder.add_cone(tip, 0.1, 0.4, builder.glowing(RIFT), Vector3(0.0, 0.0, -rad_to_deg(angle)), 4)
	builder.add_blob(CENTER, Vector3(0.88, 0.88, 0.08), DEEP_RIFT, 10)
	builder.add_blob(CENTER, Vector3(0.56, 0.56, 0.13), builder.glowing(RIFT), 8)
