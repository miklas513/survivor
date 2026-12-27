extends RefCounted

const ROBE := Color(0.33, 0.6, 0.28)
const DARK_ROBE := Color(0.18, 0.38, 0.2)
const BARK := Color(0.45, 0.3, 0.18)
const FUR := Color(0.72, 0.55, 0.36)
const SKIN := Color(0.82, 0.6, 0.44)
const HAIR := Color(0.95, 0.9, 0.78)
const EYE := Color(0.1, 0.16, 0.1)
const ANTLER := Color(0.93, 0.85, 0.68)
const BLOSSOM := Color(1.0, 0.6, 0.75)
const ORB := Color(0.7, 1.0, 0.35)

const HIP_HEIGHT := 0.45
const SHOULDER_HEIGHT := 1.12
const LEG_SWING := 0.7
const ARM_SWING := 0.45


func build(builder: RefCounted) -> void:
	for side in [-1.0, 1.0]:
		_add_foot(builder, side)
	builder.bob_with_steps()
	_add_robe(builder)
	_add_head(builder)
	for side in [-1.0, 1.0]:
		_add_antler(builder, side)
		_add_arm(builder, side)
	_add_staff(builder)


func _add_foot(builder: RefCounted, side: float) -> void:
	builder.swing_from(HIP_HEIGHT, LEG_SWING * side)
	builder.add_box(Vector3(0.14 * side, 0.08, 0.05), Vector3(0.19, 0.16, 0.32), BARK)
	builder.stop_swinging()


func _add_robe(builder: RefCounted) -> void:
	builder.add_tapered_box(Vector3(0.0, 0.46, 0.0), Vector3(0.78, 0.64, 0.68), 0.62, ROBE)
	for index in 6:
		var angle := TAU * index / 6.0
		var place := Vector3(sin(angle) * 0.34, 0.24, cos(angle) * 0.3)
		builder.add_cone(place, 0.17, 0.36, DARK_ROBE, Vector3(180.0, 0.0, 0.0), 4)
	builder.add_box(Vector3(0.0, 0.79, 0.0), Vector3(0.5, 0.09, 0.44), BARK)
	builder.add_tapered_box(Vector3(0.0, 0.98, 0.0), Vector3(0.44, 0.4, 0.36), 1.12, ROBE)
	builder.add_blob(Vector3(0.0, 1.18, -0.02), Vector3(0.42, 0.15, 0.35), FUR, 9)
	builder.add_gem(Vector3(0.0, 1.06, 0.27), 0.08, 0.2, builder.glowing(ORB), 4)


func _add_head(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 1.45, 0.04), Vector3(0.26, 0.26, 0.26), SKIN)
	builder.add_blob(Vector3(0.0, 1.55, -0.05), Vector3(0.31, 0.24, 0.3), HAIR)
	builder.add_tapered_box(Vector3(0.0, 1.18, -0.25), Vector3(0.36, 0.72, 0.14), 1.3, HAIR, Vector3(8.0, 0.0, 0.0))
	builder.add_box(Vector3(0.0, 1.6, 0.03), Vector3(0.6, 0.07, 0.6), DARK_ROBE, Vector3(-6.0, 45.0, 0.0))
	builder.add_blob(Vector3(0.21, 1.65, 0.22), Vector3(0.09, 0.07, 0.09), BLOSSOM, 5)
	for side in [-1.0, 1.0]:
		builder.add_box(Vector3(0.1 * side, 1.46, 0.28), Vector3(0.07, 0.08, 0.05), EYE)


func _add_antler(builder: RefCounted, side: float) -> void:
	builder.add_box(Vector3(0.25 * side, 1.84, -0.02), Vector3(0.07, 0.4, 0.07), ANTLER, Vector3(0.0, 0.0, -30.0 * side))
	builder.add_cone(Vector3(0.36 * side, 2.12, -0.02), 0.05, 0.3, ANTLER, Vector3(0.0, 0.0, 5.0 * side), 4)
	builder.add_cone(Vector3(0.45 * side, 1.93, 0.02), 0.045, 0.3, ANTLER, Vector3(0.0, 0.0, -65.0 * side), 4)


func _add_arm(builder: RefCounted, side: float) -> void:
	builder.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side)
	builder.add_tapered_box(Vector3(0.35 * side, 0.94, 0.06), Vector3(0.23, 0.38, 0.25), 0.7, DARK_ROBE, Vector3(-22.0, 0.0, 0.0))
	builder.add_box(Vector3(0.35 * side, 0.75, 0.2), Vector3(0.13, 0.13, 0.13), SKIN)
	builder.stop_swinging()


func _add_staff(builder: RefCounted) -> void:
	builder.swing_from(SHOULDER_HEIGHT, -ARM_SWING * 0.35)
	builder.add_box(Vector3(0.39, 0.92, 0.27), Vector3(0.08, 1.45, 0.08), BARK, Vector3(5.0, 0.0, 0.0))
	for side in [-1.0, 1.0]:
		builder.add_cone(Vector3(0.39 + 0.13 * side, 1.78, 0.35), 0.05, 0.42, BARK, Vector3(0.0, 0.0, 14.0 * side), 4)
	builder.add_blob(Vector3(0.39, 1.8, 0.35), Vector3(0.12, 0.13, 0.12), builder.glowing(ORB), 6)
	builder.stop_swinging()
