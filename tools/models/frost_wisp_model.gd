extends RefCounted

const FLIGHT_HEIGHT := 1.15
const FLAP_AMPLITUDE := 0.4
const CLOAK := Color(0.62, 0.84, 0.96)
const DARK_CLOAK := Color(0.36, 0.58, 0.82)
const FACE := Color(0.1, 0.16, 0.32)
const GLOW := Color(0.6, 1.0, 1.0)


func build(builder: RefCounted) -> void:
	builder.bob_with_steps()
	builder.add_blob(Vector3(0.0, 1.32, 0.0), Vector3(0.28, 0.28, 0.28), CLOAK, 7)
	builder.add_cone(Vector3(0.0, 1.66, -0.08), 0.18, 0.42, CLOAK, Vector3(-22.0, 0.0, 0.0), 6)
	builder.add_blob(Vector3(0.0, 1.32, 0.17), Vector3(0.18, 0.17, 0.14), FACE, 6)
	builder.add_cone(Vector3(0.0, 0.86, -0.08), 0.3, 0.72, DARK_CLOAK, Vector3(188.0, 0.0, 0.0), 7)
	for side in [-1.0, 1.0]:
		builder.add_box(Vector3(0.075 * side, 1.35, 0.3), Vector3(0.08, 0.09, 0.05), builder.glowing(GLOW))
	builder.flap_from(FLIGHT_HEIGHT, FLAP_AMPLITUDE)
	for side in [-1.0, 1.0]:
		builder.add_cone(Vector3(0.5 * side, 1.14, 0.06), 0.13, 0.62, CLOAK, Vector3(0.0, 0.0, -100.0 * side), 5)
		builder.add_gem(Vector3(0.84 * side, 1.2, 0.1), 0.09, 0.3, builder.glowing(GLOW), 4)
	builder.stop_flapping()
