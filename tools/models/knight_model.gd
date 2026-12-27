extends RefCounted

const STEEL := Color(0.74, 0.8, 0.88)
const DARK_STEEL := Color(0.45, 0.52, 0.63)
const GOLD := Color(1.0, 0.78, 0.28)
const CLOTH := Color(0.82, 0.2, 0.24)
const DARK_CLOTH := Color(0.55, 0.12, 0.18)
const VISOR := Color(0.08, 0.08, 0.13)
const EDGE := Color(0.93, 0.97, 1.0)
const LEATHER := Color(0.36, 0.22, 0.14)

const HIP_HEIGHT := 0.55
const SHOULDER_HEIGHT := 1.15
const LEG_SWING := 0.65
const ARM_SWING := 0.4


func build(builder: RefCounted) -> void:
	for side in [-1.0, 1.0]:
		_add_leg(builder, side)
	builder.bob_with_steps()
	_add_torso(builder)
	_add_helmet(builder)
	for side in [-1.0, 1.0]:
		_add_arm(builder, side)
	_add_sword(builder)
	_add_shield(builder)


func _add_leg(builder: RefCounted, side: float) -> void:
	builder.swing_from(HIP_HEIGHT, LEG_SWING * side)
	builder.add_tapered_box(Vector3(0.17 * side, 0.3, 0.0), Vector3(0.24, 0.5, 0.28), 1.1, DARK_STEEL)
	builder.add_box(Vector3(0.17 * side, 0.08, 0.06), Vector3(0.25, 0.16, 0.42), STEEL)
	builder.add_box(Vector3(0.17 * side, 0.36, 0.15), Vector3(0.16, 0.14, 0.08), GOLD)
	builder.stop_swinging()


func _add_torso(builder: RefCounted) -> void:
	builder.add_tapered_box(Vector3(0.0, 0.58, 0.0), Vector3(0.68, 0.32, 0.54), 0.85, CLOTH)
	builder.add_box(Vector3(0.0, 0.74, 0.0), Vector3(0.64, 0.09, 0.5), LEATHER)
	builder.add_tapered_box(Vector3(0.0, 0.98, 0.0), Vector3(0.6, 0.44, 0.46), 1.18, STEEL)
	builder.add_box(Vector3(0.0, 1.0, 0.26), Vector3(0.12, 0.34, 0.06), GOLD)
	builder.add_box(Vector3(0.0, 1.04, 0.27), Vector3(0.32, 0.1, 0.06), GOLD)
	builder.add_tapered_box(Vector3(0.0, 0.74, -0.32), Vector3(0.86, 0.96, 0.07), 0.7, DARK_CLOTH, Vector3(10.0, 0.0, 0.0))


func _add_helmet(builder: RefCounted) -> void:
	builder.add_tapered_box(Vector3(0.0, 1.48, 0.02), Vector3(0.48, 0.44, 0.5), 0.88, STEEL)
	builder.add_blob(Vector3(0.0, 1.7, 0.02), Vector3(0.26, 0.12, 0.27), DARK_STEEL)
	builder.add_box(Vector3(0.0, 1.52, 0.27), Vector3(0.38, 0.09, 0.05), VISOR)
	builder.add_box(Vector3(0.0, 1.48, 0.29), Vector3(0.06, 0.36, 0.05), GOLD)
	builder.add_tapered_box(Vector3(0.0, 1.88, -0.06), Vector3(0.11, 0.26, 0.6), 0.75, CLOTH, Vector3(-8.0, 0.0, 0.0))
	builder.add_cone(Vector3(0.0, 1.72, -0.42), 0.1, 0.44, CLOTH, Vector3(-145.0, 0.0, 0.0), 5)


func _add_arm(builder: RefCounted, side: float) -> void:
	builder.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side)
	builder.add_blob(Vector3(0.44 * side, 1.16, 0.0), Vector3(0.22, 0.17, 0.24), STEEL, 7)
	builder.add_box(Vector3(0.44 * side, 1.1, 0.0), Vector3(0.36, 0.05, 0.4), GOLD)
	builder.add_tapered_box(Vector3(0.45 * side, 0.9, 0.08), Vector3(0.18, 0.36, 0.2), 0.95, DARK_STEEL, Vector3(-20.0, 0.0, 0.0))
	builder.add_box(Vector3(0.45 * side, 0.72, 0.18), Vector3(0.18, 0.16, 0.18), STEEL)
	builder.stop_swinging()


func _add_sword(builder: RefCounted) -> void:
	var tilt := Vector3(28.0, 0.0, -10.0)
	builder.swing_from(SHOULDER_HEIGHT, -ARM_SWING)
	builder.add_box(Vector3(0.47, 0.78, 0.22), Vector3(0.36, 0.07, 0.11), GOLD, tilt)
	builder.add_box(Vector3(0.45, 0.64, 0.15), Vector3(0.08, 0.24, 0.08), LEATHER, tilt)
	builder.add_box(Vector3(0.55, 1.2, 0.45), Vector3(0.16, 0.86, 0.06), EDGE, tilt)
	builder.add_cone(Vector3(0.64, 1.69, 0.71), 0.1, 0.24, EDGE, tilt, 4)
	builder.stop_swinging()


func _add_shield(builder: RefCounted) -> void:
	var turn := Vector3(0.0, -25.0, 0.0)
	builder.swing_from(SHOULDER_HEIGHT, ARM_SWING * 0.5)
	builder.add_tapered_box(Vector3(-0.56, 0.86, 0.26), Vector3(0.36, 0.66, 0.08), 1.5, GOLD, turn)
	builder.add_tapered_box(Vector3(-0.58, 0.87, 0.3), Vector3(0.27, 0.54, 0.08), 1.55, CLOTH, turn)
	builder.add_gem(Vector3(-0.6, 0.92, 0.35), 0.1, 0.26, EDGE, 4)
	builder.stop_swinging()
