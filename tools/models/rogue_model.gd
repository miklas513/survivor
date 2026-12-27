extends RefCounted

const CLOAK := Color(0.2, 0.42, 0.42)
const DARK_CLOAK := Color(0.11, 0.24, 0.28)
const LEATHER := Color(0.42, 0.26, 0.18)
const TROUSERS := Color(0.2, 0.19, 0.27)
const SCARF := Color(0.88, 0.24, 0.32)
const SKIN := Color(0.93, 0.74, 0.58)
const HAIR := Color(0.78, 0.34, 0.16)
const EYE := Color(0.1, 0.1, 0.16)
const EDGE := Color(0.92, 0.97, 1.0)
const BUCKLE := Color(1.0, 0.78, 0.28)

const HIP_HEIGHT := 0.58
const SHOULDER_HEIGHT := 1.12
const LEG_SWING := 0.9
const ARM_SWING := 0.7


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
	builder.add_tapered_box(Vector3(0.13 * side, 0.38, 0.0), Vector3(0.17, 0.42, 0.2), 1.15, TROUSERS)
	builder.add_box(Vector3(0.13 * side, 0.14, 0.02), Vector3(0.19, 0.26, 0.22), LEATHER)
	builder.add_box(Vector3(0.13 * side, 0.05, 0.1), Vector3(0.18, 0.1, 0.3), LEATHER)
	builder.stop_swinging()


func _add_torso(builder: RefCounted) -> void:
	builder.add_tapered_box(Vector3(0.0, 0.66, 0.0), Vector3(0.52, 0.24, 0.4), 0.8, CLOAK)
	builder.add_tapered_box(Vector3(0.0, 0.94, 0.0), Vector3(0.4, 0.42, 0.32), 1.15, LEATHER)
	builder.add_box(Vector3(0.0, 0.76, 0.0), Vector3(0.46, 0.08, 0.38), DARK_CLOAK)
	builder.add_box(Vector3(0.0, 0.76, 0.2), Vector3(0.12, 0.11, 0.05), BUCKLE)
	builder.add_box(Vector3(0.0, 0.96, 0.18), Vector3(0.1, 0.5, 0.05), DARK_CLOAK, Vector3(0.0, 0.0, 38.0))
	builder.add_tapered_box(Vector3(0.0, 0.78, -0.24), Vector3(0.68, 0.8, 0.06), 0.6, DARK_CLOAK, Vector3(12.0, 0.0, 0.0))
	builder.add_blob(Vector3(0.0, 1.2, 0.02), Vector3(0.29, 0.11, 0.26), SCARF)
	builder.add_tapered_box(Vector3(0.14, 1.06, -0.36), Vector3(0.14, 0.12, 0.5), 0.7, SCARF, Vector3(20.0, -14.0, 0.0))


func _add_head(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 1.42, 0.05), Vector3(0.24, 0.24, 0.24), SKIN)
	builder.add_blob(Vector3(0.0, 1.5, -0.03), Vector3(0.32, 0.3, 0.32), CLOAK)
	builder.add_cone(Vector3(0.0, 1.66, -0.24), 0.2, 0.46, CLOAK, Vector3(-68.0, 0.0, 0.0), 5)
	builder.add_box(Vector3(0.0, 1.41, 0.27), Vector3(0.36, 0.16, 0.06), SKIN)
	builder.add_box(Vector3(0.0, 1.52, 0.27), Vector3(0.38, 0.08, 0.08), HAIR, Vector3(0.0, 0.0, 7.0))
	builder.add_box(Vector3(0.0, 1.31, 0.26), Vector3(0.36, 0.1, 0.1), SCARF)
	for side in [-1.0, 1.0]:
		builder.add_box(Vector3(0.09 * side, 1.43, 0.3), Vector3(0.07, 0.07, 0.04), EYE)
		builder.add_cone(Vector3(0.2 * side, 1.22, 0.2), 0.07, 0.38, HAIR, Vector3(180.0, 0.0, 0.0), 5)


func _add_arm(builder: RefCounted, side: float) -> void:
	builder.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side)
	builder.add_blob(Vector3(0.31 * side, 1.1, 0.0), Vector3(0.14, 0.12, 0.15), DARK_CLOAK, 6)
	builder.add_box(Vector3(0.34 * side, 0.94, 0.04), Vector3(0.13, 0.3, 0.14), CLOAK, Vector3(-14.0, 0.0, 0.0))
	builder.add_box(Vector3(0.35 * side, 0.77, 0.13), Vector3(0.15, 0.14, 0.17), LEATHER)
	builder.add_box(Vector3(0.36 * side, 0.77, 0.26), Vector3(0.2, 0.1, 0.05), BUCKLE)
	builder.add_cone(Vector3(0.36 * side, 0.79, 0.52), 0.09, 0.5, EDGE, Vector3(86.0, 0.0, 0.0), 4)
	builder.stop_swinging()
