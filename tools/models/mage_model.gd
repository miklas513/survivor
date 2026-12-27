extends RefCounted

const ROBE := Color(0.45, 0.3, 0.92)
const DARK_ROBE := Color(0.29, 0.2, 0.64)
const GOLD := Color(1.0, 0.78, 0.28)
const SKIN := Color(0.95, 0.76, 0.6)
const BEARD := Color(0.95, 0.95, 0.98)
const EYE := Color(0.12, 0.1, 0.2)
const BOOT := Color(0.33, 0.21, 0.14)
const WOOD := Color(0.47, 0.31, 0.18)
const ORB := Color(0.3, 0.9, 1.0)

const HIP_HEIGHT := 0.45
const SHOULDER_HEIGHT := 1.12
const LEG_SWING := 0.7
const ARM_SWING := 0.45


func build(builder: RefCounted) -> void:
	for side in [-1.0, 1.0]:
		_add_boot(builder, side)
	builder.bob_with_steps()
	_add_robe(builder)
	_add_face(builder)
	_add_hat(builder)
	for side in [-1.0, 1.0]:
		_add_arm(builder, side)
	_add_staff(builder)


func _add_boot(builder: RefCounted, side: float) -> void:
	builder.swing_from(HIP_HEIGHT, LEG_SWING * side)
	builder.add_box(Vector3(0.14 * side, 0.08, 0.05), Vector3(0.19, 0.16, 0.34), BOOT)
	builder.stop_swinging()


func _add_robe(builder: RefCounted) -> void:
	builder.add_tapered_box(Vector3(0.0, 0.45, 0.0), Vector3(0.76, 0.66, 0.66), 0.68, ROBE)
	builder.add_box(Vector3(0.0, 0.16, 0.0), Vector3(0.79, 0.08, 0.69), GOLD)
	builder.add_tapered_box(Vector3(0.0, 0.98, 0.0), Vector3(0.5, 0.44, 0.4), 1.1, ROBE)
	builder.add_box(Vector3(0.0, 0.79, 0.0), Vector3(0.55, 0.1, 0.48), GOLD)
	builder.add_tapered_box(Vector3(0.0, 0.72, -0.25), Vector3(0.74, 0.96, 0.07), 0.7, DARK_ROBE, Vector3(9.0, 0.0, 0.0))
	builder.add_blob(Vector3(0.0, 1.2, 0.0), Vector3(0.37, 0.12, 0.31), DARK_ROBE)


func _add_face(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 1.43, 0.02), Vector3(0.27, 0.26, 0.27), SKIN)
	builder.add_cone(Vector3(0.0, 1.16, 0.23), 0.22, 0.48, BEARD, Vector3(172.0, 0.0, 0.0), 6)
	builder.add_box(Vector3(0.0, 1.41, 0.3), Vector3(0.08, 0.09, 0.1), SKIN)
	for side in [-1.0, 1.0]:
		builder.add_box(Vector3(0.11 * side, 1.46, 0.26), Vector3(0.07, 0.08, 0.05), EYE)


func _add_hat(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 1.61, 0.0), Vector3(0.52, 0.05, 0.52), DARK_ROBE, 10)
	builder.add_tapered_box(Vector3(0.0, 1.68, 0.0), Vector3(0.5, 0.12, 0.5), 0.95, GOLD, Vector3(0.0, 45.0, 0.0))
	builder.add_tapered_box(Vector3(0.0, 1.87, -0.02), Vector3(0.46, 0.34, 0.46), 0.6, ROBE, Vector3(-6.0, 45.0, 0.0))
	builder.add_cone(Vector3(0.0, 2.15, -0.12), 0.18, 0.42, ROBE, Vector3(-32.0, 0.0, 0.0), 5)
	builder.add_gem(Vector3(0.0, 1.7, 0.29), 0.07, 0.17, builder.glowing(ORB), 4)


func _add_arm(builder: RefCounted, side: float) -> void:
	builder.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side)
	builder.add_tapered_box(Vector3(0.36 * side, 0.94, 0.06), Vector3(0.24, 0.38, 0.26), 0.7, ROBE, Vector3(-22.0, 0.0, 0.0))
	builder.add_box(Vector3(0.36 * side, 0.79, 0.14), Vector3(0.26, 0.06, 0.28), GOLD, Vector3(-22.0, 0.0, 0.0))
	builder.add_box(Vector3(0.36 * side, 0.74, 0.2), Vector3(0.13, 0.13, 0.13), SKIN)
	builder.stop_swinging()


func _add_staff(builder: RefCounted) -> void:
	builder.swing_from(SHOULDER_HEIGHT, -ARM_SWING * 0.35)
	builder.add_box(Vector3(0.4, 0.95, 0.27), Vector3(0.07, 1.5, 0.07), WOOD, Vector3(5.0, 0.0, 0.0))
	for side in [-1.0, 1.0]:
		builder.add_box(Vector3(0.4 + 0.1 * side, 1.77, 0.34), Vector3(0.05, 0.24, 0.06), GOLD, Vector3(0.0, 0.0, -18.0 * side))
	builder.add_gem(Vector3(0.4, 1.88, 0.34), 0.12, 0.32, builder.glowing(ORB))
	builder.stop_swinging()
