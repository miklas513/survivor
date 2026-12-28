extends RefCounted

const HIP_HEIGHT := 0.35
const LEG_SWING := 0.6
const SHELL := Color(0.1, 0.42, 0.52)
const LIGHT_SHELL := Color(0.16, 0.6, 0.62)
const DARK := Color(0.1, 0.12, 0.2)
const GOLD := Color(1.0, 0.76, 0.26)
const EYE := Color(1.0, 0.4, 0.16)


func build(builder: RefCounted) -> void:
	for pair in 3:
		for side in [-1.0, 1.0]:
			var direction := 1.0 if pair % 2 == 0 else -1.0
			builder.swing_from(HIP_HEIGHT, LEG_SWING * side * direction)
			builder.add_box(Vector3(0.5 * side, 0.22, 0.32 - 0.32 * pair), Vector3(0.09, 0.5, 0.1), DARK, Vector3(0.0, 0.0, 42.0 * side))
			builder.stop_swinging()
	builder.bob_with_steps()
	builder.add_blob(Vector3(0.0, 0.42, -0.12), Vector3(0.46, 0.34, 0.54), DARK, 8)
	for side in [-1.0, 1.0]:
		builder.add_blob(Vector3(0.18 * side, 0.52, -0.18), Vector3(0.28, 0.32, 0.5), SHELL, 7)
		builder.add_blob(Vector3(0.16 * side, 0.74, -0.14), Vector3(0.13, 0.1, 0.26), LIGHT_SHELL, 6)
		builder.add_box(Vector3(0.12 * side, 0.52, 0.52), Vector3(0.1, 0.1, 0.08), builder.glowing(EYE))
		builder.add_cone(Vector3(0.13 * side, 0.42, 0.72), 0.07, 0.4, GOLD, Vector3(78.0, -14.0 * side, 0.0), 4)
	builder.add_box(Vector3(0.0, 0.8, -0.16), Vector3(0.05, 0.08, 0.72), GOLD)
	builder.add_blob(Vector3(0.0, 0.5, 0.36), Vector3(0.32, 0.22, 0.22), GOLD, 7)
