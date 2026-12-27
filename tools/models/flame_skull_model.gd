extends RefCounted

const FLIGHT_HEIGHT := 1.2
const FLAP_AMPLITUDE := 0.25
const BONE := Color(0.93, 0.84, 0.7)
const DARK_BONE := Color(0.66, 0.5, 0.42)
const SOCKET := Color(0.16, 0.05, 0.06)
const FLAME := Color(1.0, 0.42, 0.08)
const HOT_FLAME := Color(1.0, 0.78, 0.2)
const FLAME_COUNT := 7


func build(builder: RefCounted) -> void:
	builder.bob_with_steps()
	builder.add_blob(Vector3(0.0, FLIGHT_HEIGHT, 0.05), Vector3(0.3, 0.29, 0.31), BONE, 8)
	builder.add_tapered_box(Vector3(0.0, 0.94, 0.17), Vector3(0.28, 0.18, 0.24), 1.2, DARK_BONE)
	for side in [-1.0, 1.0]:
		builder.add_blob(Vector3(0.12 * side, 1.21, 0.31), Vector3(0.09, 0.09, 0.06), SOCKET, 6)
		builder.add_box(Vector3(0.12 * side, 1.21, 0.37), Vector3(0.07, 0.07, 0.04), builder.glowing(HOT_FLAME))
	for tooth in 4:
		builder.add_box(Vector3(-0.09 + 0.06 * tooth, 0.98, 0.31), Vector3(0.035, 0.09, 0.03), BONE)
	builder.flap_from(FLIGHT_HEIGHT, FLAP_AMPLITUDE)
	for flame in FLAME_COUNT:
		var share := flame / float(FLAME_COUNT - 1) - 0.5
		var color := HOT_FLAME if flame % 2 == 0 else FLAME
		var place := Vector3(share * 0.62, 1.5 - absf(share) * 0.45, -0.18)
		builder.add_cone(place, 0.13, 0.62 - absf(share) * 0.3, builder.glowing(color), Vector3(-34.0, 0.0, -70.0 * share), 5)
	builder.stop_flapping()
