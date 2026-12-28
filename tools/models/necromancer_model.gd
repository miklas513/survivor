extends RefCounted

const ROBE := Color(0.2, 0.17, 0.28)
const DARK_ROBE := Color(0.12, 0.1, 0.18)
const TRIM := Color(0.34, 0.72, 0.46)
const BONE := Color(0.9, 0.86, 0.72)
const SKIN := Color(0.72, 0.8, 0.72)
const SHADOW := Color(0.06, 0.05, 0.09)
const SOUL := Color(0.35, 1.0, 0.55)
const WOOD := Color(0.28, 0.2, 0.2)
const BLADE := Color(0.75, 0.84, 0.82)

const HIP_HEIGHT := 0.45
const SHOULDER_HEIGHT := 1.14
const LEG_SWING := 0.7
const ARM_SWING := 0.4


func build(builder: RefCounted) -> void:
	for side in [-1.0, 1.0]:
		_add_boot(builder, side)
	builder.bob_with_steps()
	_add_robe(builder)
	_add_hood(builder)
	for side in [-1.0, 1.0]:
		_add_arm(builder, side)
	_add_scythe(builder)


func _add_boot(builder: RefCounted, side: float) -> void:
	builder.swing_from(HIP_HEIGHT, LEG_SWING * side)
	builder.add_box(Vector3(0.14 * side, 0.08, 0.05), Vector3(0.18, 0.16, 0.32), SHADOW)
	builder.stop_swinging()


func _add_robe(builder: RefCounted) -> void:
	builder.add_tapered_box(Vector3(0.0, 0.46, 0.0), Vector3(0.8, 0.7, 0.68), 0.6, ROBE)
	builder.add_box(Vector3(0.0, 0.15, 0.0), Vector3(0.82, 0.05, 0.7), TRIM)
	builder.add_tapered_box(Vector3(0.0, 0.99, 0.0), Vector3(0.46, 0.44, 0.36), 1.15, ROBE)
	builder.add_box(Vector3(0.0, 0.62, 0.27), Vector3(0.14, 0.66, 0.06), DARK_ROBE, Vector3(-10.0, 0.0, 0.0))
	builder.add_box(Vector3(0.0, 0.8, 0.0), Vector3(0.52, 0.08, 0.44), BONE)
	builder.add_blob(Vector3(0.0, 0.82, 0.25), Vector3(0.1, 0.1, 0.06), BONE, 6)
	builder.add_tapered_box(Vector3(0.0, 0.7, -0.27), Vector3(0.86, 1.0, 0.07), 0.6, DARK_ROBE, Vector3(10.0, 0.0, 0.0))
	for side in [-1.0, 1.0]:
		builder.add_blob(Vector3(0.32 * side, 1.2, 0.0), Vector3(0.2, 0.13, 0.22), DARK_ROBE, 6)
		builder.add_cone(Vector3(0.38 * side, 1.38, 0.0), 0.06, 0.28, BONE, Vector3(0.0, 0.0, -24.0 * side), 4)
		builder.add_cone(Vector3(0.24 * side, 1.38, -0.08), 0.05, 0.22, BONE, Vector3(0.0, 0.0, -12.0 * side), 4)


func _add_hood(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 1.5, -0.03), Vector3(0.34, 0.33, 0.34), DARK_ROBE)
	builder.add_cone(Vector3(0.0, 1.76, -0.22), 0.2, 0.5, DARK_ROBE, Vector3(-48.0, 0.0, 0.0), 5)
	builder.add_blob(Vector3(0.0, 1.46, 0.15), Vector3(0.23, 0.24, 0.17), SHADOW)
	builder.add_tapered_box(Vector3(0.0, 1.34, 0.26), Vector3(0.18, 0.16, 0.1), 1.3, SKIN)
	for side in [-1.0, 1.0]:
		builder.add_box(Vector3(0.1 * side, 1.49, 0.31), Vector3(0.09, 0.06, 0.04), builder.glowing(SOUL))


func _add_arm(builder: RefCounted, side: float) -> void:
	builder.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side)
	builder.add_tapered_box(Vector3(0.38 * side, 0.94, 0.06), Vector3(0.28, 0.4, 0.28), 0.6, ROBE, Vector3(-22.0, 0.0, 0.0))
	builder.add_box(Vector3(0.38 * side, 0.78, 0.14), Vector3(0.3, 0.05, 0.3), TRIM, Vector3(-22.0, 0.0, 0.0))
	builder.add_box(Vector3(0.38 * side, 0.73, 0.2), Vector3(0.12, 0.13, 0.13), BONE)
	builder.stop_swinging()


func _add_scythe(builder: RefCounted) -> void:
	builder.swing_from(SHOULDER_HEIGHT, -ARM_SWING * 0.35)
	builder.add_box(Vector3(0.42, 0.98, 0.27), Vector3(0.06, 1.7, 0.06), WOOD, Vector3(4.0, 0.0, 0.0))
	builder.add_box(Vector3(0.42, 1.8, 0.33), Vector3(0.12, 0.14, 0.12), BONE)
	builder.add_box(Vector3(0.24, 1.9, 0.33), Vector3(0.4, 0.16, 0.04), BLADE, Vector3(0.0, 0.0, -8.0))
	builder.add_cone(Vector3(-0.08, 1.82, 0.33), 0.09, 0.44, BLADE, Vector3(0.0, 0.0, 118.0), 4)
	builder.add_gem(Vector3(0.42, 1.99, 0.33), 0.08, 0.22, builder.glowing(SOUL))
	builder.stop_swinging()
