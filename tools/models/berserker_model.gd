extends RefCounted

const SKIN := Color(0.86, 0.6, 0.45)
const SHADED_SKIN := Color(0.7, 0.45, 0.34)
const WAR_PAINT := Color(0.78, 0.14, 0.12)
const FUR := Color(0.36, 0.25, 0.18)
const DARK_FUR := Color(0.22, 0.15, 0.13)
const HAIR := Color(0.85, 0.36, 0.12)
const TROUSERS := Color(0.34, 0.28, 0.3)
const LEATHER := Color(0.28, 0.17, 0.12)
const IRON := Color(0.6, 0.65, 0.72)
const EDGE := Color(0.92, 0.95, 1.0)
const HORN := Color(0.92, 0.85, 0.68)
const RAGE := Color(1.0, 0.35, 0.15)

const HIP_HEIGHT := 0.6
const SHOULDER_HEIGHT := 1.2
const LEG_SWING := 0.85
const ARM_SWING := 0.65


func build(builder: RefCounted) -> void:
	for side in [-1.0, 1.0]:
		_add_leg(builder, side)
	builder.bob_with_steps()
	_add_torso(builder)
	_add_head(builder)
	for side in [-1.0, 1.0]:
		_add_arm(builder, side)


func _add_leg(builder: RefCounted, side: float) -> void:
	builder.swing_from(HIP_HEIGHT, LEG_SWING * side)
	builder.add_tapered_box(Vector3(0.17 * side, 0.41, 0.0), Vector3(0.22, 0.4, 0.24), 1.15, TROUSERS)
	builder.add_blob(Vector3(0.17 * side, 0.27, 0.01), Vector3(0.16, 0.08, 0.17), FUR, 6)
	builder.add_box(Vector3(0.17 * side, 0.13, 0.03), Vector3(0.21, 0.26, 0.26), LEATHER)
	builder.add_box(Vector3(0.17 * side, 0.05, 0.12), Vector3(0.21, 0.1, 0.34), LEATHER)
	builder.stop_swinging()


func _add_torso(builder: RefCounted) -> void:
	builder.add_tapered_box(Vector3(0.0, 0.62, 0.0), Vector3(0.6, 0.26, 0.44), 0.9, FUR)
	builder.add_box(Vector3(0.0, 0.76, 0.0), Vector3(0.54, 0.09, 0.4), LEATHER)
	builder.add_box(Vector3(0.0, 0.76, 0.21), Vector3(0.16, 0.14, 0.05), IRON)
	builder.add_tapered_box(Vector3(0.0, 1.0, 0.0), Vector3(0.48, 0.44, 0.34), 1.35, SKIN)
	builder.add_box(Vector3(0.0, 0.95, 0.19), Vector3(0.05, 0.3, 0.04), SHADED_SKIN)
	for side in [-1.0, 1.0]:
		builder.add_box(Vector3(0.15 * side, 1.09, 0.2), Vector3(0.24, 0.17, 0.06), SKIN)
		builder.add_box(Vector3(0.17 * side, 1.09, 0.235), Vector3(0.06, 0.26, 0.02), WAR_PAINT, Vector3(0.0, 0.0, 28.0 * side))
		builder.add_blob(Vector3(0.36 * side, 1.26, -0.02), Vector3(0.24, 0.16, 0.26), FUR, 7)
	builder.add_tapered_box(Vector3(0.0, 0.8, -0.26), Vector3(0.62, 0.86, 0.09), 1.2, DARK_FUR, Vector3(8.0, 0.0, 0.0))


func _add_head(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 1.5, 0.05), Vector3(0.25, 0.25, 0.25), SKIN)
	builder.add_box(Vector3(0.0, 1.55, 0.29), Vector3(0.36, 0.06, 0.03), WAR_PAINT)
	builder.add_cone(Vector3(0.0, 1.22, 0.23), 0.24, 0.5, HAIR, Vector3(170.0, 0.0, 0.0), 6)
	builder.add_box(Vector3(0.0, 1.41, 0.29), Vector3(0.3, 0.08, 0.08), HAIR)
	builder.add_blob(Vector3(0.0, 1.62, -0.03), Vector3(0.29, 0.19, 0.3), IRON)
	builder.add_box(Vector3(0.0, 1.58, 0.0), Vector3(0.56, 0.07, 0.54), LEATHER)
	for side in [-1.0, 1.0]:
		builder.add_box(Vector3(0.1 * side, 1.49, 0.29), Vector3(0.08, 0.06, 0.04), builder.glowing(RAGE))
		builder.add_cone(Vector3(0.34 * side, 1.68, 0.0), 0.1, 0.26, HORN, Vector3(0.0, 0.0, -72.0 * side), 5)
		builder.add_cone(Vector3(0.46 * side, 1.86, 0.0), 0.08, 0.36, HORN, Vector3(0.0, 0.0, -8.0 * side), 5)


func _add_arm(builder: RefCounted, side: float) -> void:
	builder.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side)
	builder.add_tapered_box(Vector3(0.44 * side, 1.02, 0.02), Vector3(0.19, 0.34, 0.2), 1.15, SKIN, Vector3(-10.0, 0.0, 0.0))
	builder.add_box(Vector3(0.45 * side, 0.82, 0.1), Vector3(0.2, 0.2, 0.22), LEATHER)
	builder.add_box(Vector3(0.45 * side, 0.7, 0.18), Vector3(0.16, 0.14, 0.17), SHADED_SKIN)
	builder.add_box(Vector3(0.47 * side, 0.74, 0.42), Vector3(0.06, 0.06, 0.74), LEATHER)
	builder.add_box(Vector3(0.47 * side, 0.74, 0.72), Vector3(0.08, 0.14, 0.14), IRON)
	builder.add_tapered_box(Vector3(0.47 * side, 0.92, 0.72), Vector3(0.05, 0.26, 0.2), 1.8, IRON)
	builder.add_tapered_box(Vector3(0.47 * side, 1.06, 0.72), Vector3(0.04, 0.06, 0.4), 1.1, EDGE)
	builder.stop_swinging()
