extends RefCounted

const SKIN := Color(0.5, 0.82, 0.25)
const DARK_SKIN := Color(0.34, 0.62, 0.18)
const TUNIC := Color(0.82, 0.42, 0.14)
const LEATHER := Color(0.38, 0.22, 0.12)
const EYE := Color(1.0, 0.92, 0.25)
const PUPIL := Color(0.12, 0.08, 0.08)
const TOOTH := Color(0.96, 0.93, 0.8)
const STEEL := Color(0.75, 0.79, 0.82)

const HIP_HEIGHT := 0.34
const SHOULDER_HEIGHT := 0.66
const LEG_SWING := 0.8
const ARM_SWING := 0.7


func build(builder: RefCounted) -> void:
	for side in [-1.0, 1.0]:
		_add_leg(builder, side)
	builder.bob_with_steps()
	_add_torso(builder)
	_add_head(builder)
	for side in [-1.0, 1.0]:
		_add_arm(builder, side)
	_add_dagger(builder)


func _add_leg(builder: RefCounted, side: float) -> void:
	builder.swing_from(HIP_HEIGHT, LEG_SWING * side)
	builder.add_box(Vector3(0.12 * side, 0.21, 0.0), Vector3(0.13, 0.28, 0.13), DARK_SKIN)
	builder.add_box(Vector3(0.12 * side, 0.05, 0.05), Vector3(0.16, 0.1, 0.28), LEATHER)
	builder.stop_swinging()


func _add_torso(builder: RefCounted) -> void:
	builder.add_tapered_box(Vector3(0.0, 0.5, 0.0), Vector3(0.44, 0.42, 0.34), 0.75, TUNIC)
	builder.add_box(Vector3(0.0, 0.42, 0.0), Vector3(0.44, 0.08, 0.36), LEATHER)


func _add_head(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 0.96, 0.05), Vector3(0.31, 0.27, 0.29), SKIN)
	builder.add_cone(Vector3(0.0, 0.9, 0.4), 0.07, 0.24, DARK_SKIN, Vector3(105.0, 0.0, 0.0), 5)
	builder.add_box(Vector3(0.0, 0.8, 0.27), Vector3(0.24, 0.04, 0.06), PUPIL)
	for side in [-1.0, 1.0]:
		var ear := Vector3(0.45 * side, 1.04, 0.0)
		builder.add_cone(ear, 0.13, 0.46, SKIN, Vector3(0.0, 0.0, -72.0 * side), 4)
		builder.add_box(Vector3(0.12 * side, 1.02, 0.29), Vector3(0.14, 0.12, 0.08), builder.glowing(EYE))
		builder.add_box(Vector3(0.1 * side, 1.01, 0.335), Vector3(0.05, 0.07, 0.02), PUPIL)
		builder.add_cone(Vector3(0.08 * side, 0.83, 0.3), 0.03, 0.09, TOOTH, Vector3.ZERO, 4)


func _add_arm(builder: RefCounted, side: float) -> void:
	builder.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side)
	builder.add_box(Vector3(0.27 * side, 0.54, 0.02), Vector3(0.11, 0.28, 0.12), SKIN)
	builder.add_box(Vector3(0.27 * side, 0.43, 0.14), Vector3(0.11, 0.11, 0.26), SKIN)
	builder.stop_swinging()


func _add_dagger(builder: RefCounted) -> void:
	builder.swing_from(SHOULDER_HEIGHT, -ARM_SWING)
	var tilt := Vector3(55.0, 0.0, 0.0)
	builder.add_box(Vector3(0.27, 0.45, 0.29), Vector3(0.14, 0.05, 0.08), LEATHER, tilt)
	builder.add_tapered_box(Vector3(0.27, 0.57, 0.46), Vector3(0.1, 0.38, 0.04), 0.3, STEEL, tilt)
	builder.stop_swinging()
