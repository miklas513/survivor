extends RefCounted

const HIP_HEIGHT := 0.4
const LEG_SWING := 0.6
const SKIN := Color(0.36, 0.5, 0.2)
const DARK_SKIN := Color(0.22, 0.34, 0.17)
const BELLY := Color(0.76, 0.74, 0.44)
const WART := Color(0.66, 0.78, 0.22)
const EYE := Color(1.0, 0.76, 0.15)
const MOUTH := Color(0.32, 0.1, 0.14)


func build(builder: RefCounted) -> void:
	for side in [-1.0, 1.0]:
		builder.swing_from(HIP_HEIGHT, LEG_SWING * side)
		builder.add_blob(Vector3(0.42 * side, 0.32, -0.2), Vector3(0.2, 0.26, 0.32), DARK_SKIN, 7)
		builder.add_box(Vector3(0.48 * side, 0.05, 0.02), Vector3(0.24, 0.1, 0.42), SKIN)
		builder.swing_from(HIP_HEIGHT, -LEG_SWING * side)
		builder.add_box(Vector3(0.32 * side, 0.22, 0.42), Vector3(0.13, 0.36, 0.14), DARK_SKIN)
		builder.add_box(Vector3(0.34 * side, 0.05, 0.5), Vector3(0.24, 0.1, 0.26), SKIN)
		builder.stop_swinging()
	builder.bob_with_steps()
	builder.add_blob(Vector3(0.0, 0.52, -0.06), Vector3(0.48, 0.38, 0.54), SKIN, 8)
	builder.add_blob(Vector3(0.0, 0.42, 0.24), Vector3(0.4, 0.28, 0.32), BELLY, 8)
	builder.add_blob(Vector3(0.0, 0.74, 0.34), Vector3(0.4, 0.22, 0.3), SKIN, 8)
	builder.add_box(Vector3(0.0, 0.66, 0.6), Vector3(0.52, 0.05, 0.1), MOUTH)
	for side in [-1.0, 1.0]:
		builder.add_blob(Vector3(0.23 * side, 0.94, 0.36), Vector3(0.14, 0.14, 0.14), DARK_SKIN, 6)
		builder.add_blob(Vector3(0.24 * side, 0.96, 0.46), Vector3(0.09, 0.09, 0.07), builder.glowing(EYE), 6)
		builder.add_blob(Vector3(0.22 * side, 0.84, -0.18), Vector3(0.09, 0.08, 0.09), WART, 5)
		builder.add_blob(Vector3(0.1 * side, 0.82, -0.4 + 0.1 * side), Vector3(0.08, 0.07, 0.08), WART, 5)
