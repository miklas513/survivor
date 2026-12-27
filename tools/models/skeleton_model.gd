extends RefCounted

const GAP := Color(0.13, 0.1, 0.14)
const BLADE := Color(0.62, 0.66, 0.7)
const GRIP := Color(0.3, 0.19, 0.12)

const HIP_HEIGHT := 0.62
const SHOULDER_HEIGHT := 1.12
const LEG_SWING := 0.65
const ARM_SWING := 0.5

var bone := Color(0.93, 0.89, 0.76)
var shaded_bone := Color(0.76, 0.7, 0.56)
var eye := Color(0.25, 0.85, 1.0)
var cloth := Color(0.5, 0.13, 0.15)


func build(builder: RefCounted) -> void:
	_add_leg(builder, -1.0)
	_add_leg(builder, 1.0)
	builder.bob_with_steps()
	_add_torso(builder)
	_add_skull(builder)
	_add_arm(builder, -1.0)
	_add_arm(builder, 1.0)
	_add_equipment(builder)


func _add_leg(builder: RefCounted, side: float) -> void:
	builder.swing_from(HIP_HEIGHT, LEG_SWING * side)
	builder.add_box(Vector3(0.14 * side, 0.45, 0.0), Vector3(0.1, 0.34, 0.1), bone)
	builder.add_box(Vector3(0.14 * side, 0.29, 0.02), Vector3(0.14, 0.1, 0.14), shaded_bone)
	builder.add_box(Vector3(0.14 * side, 0.16, 0.0), Vector3(0.09, 0.22, 0.09), bone)
	builder.add_box(Vector3(0.14 * side, 0.04, 0.06), Vector3(0.15, 0.08, 0.28), shaded_bone)
	builder.stop_swinging()


func _add_torso(builder: RefCounted) -> void:
	builder.add_tapered_box(Vector3(0.0, 0.64, 0.0), Vector3(0.36, 0.13, 0.22), 1.15, shaded_bone)
	builder.add_tapered_box(Vector3(0.0, 0.5, 0.11), Vector3(0.2, 0.28, 0.04), 1.4, cloth)
	builder.add_tapered_box(Vector3(0.0, 0.5, -0.11), Vector3(0.2, 0.28, 0.04), 1.4, cloth)
	builder.add_box(Vector3(0.0, 0.94, 0.0), Vector3(0.3, 0.44, 0.2), GAP)
	for rib in 3:
		var width := 0.42 + 0.06 * rib
		builder.add_box(Vector3(0.0, 0.81 + 0.13 * rib, 0.01), Vector3(width, 0.07, 0.3), bone)
	builder.add_box(Vector3(0.0, 0.94, 0.15), Vector3(0.08, 0.36, 0.05), shaded_bone)
	builder.add_box(Vector3(0.0, 1.2, 0.0), Vector3(0.1, 0.12, 0.1), shaded_bone)


func _add_skull(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 1.5, 0.0), Vector3(0.31, 0.28, 0.32), bone)
	builder.add_tapered_box(Vector3(0.0, 1.29, 0.12), Vector3(0.26, 0.14, 0.26), 1.2, shaded_bone)
	builder.add_box(Vector3(0.0, 1.29, 0.27), Vector3(0.2, 0.03, 0.03), GAP)
	builder.add_box(Vector3(0.0, 1.38, 0.31), Vector3(0.05, 0.06, 0.05), GAP)
	for side in [-1.0, 1.0]:
		builder.add_box(Vector3(0.12 * side, 1.48, 0.27), Vector3(0.15, 0.14, 0.12), GAP)
		var eye_position := Vector3(0.12 * side, 1.48, 0.335)
		builder.add_box(eye_position, Vector3(0.07, 0.07, 0.03), builder.glowing(eye))


func _add_arm(builder: RefCounted, side: float) -> void:
	builder.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side)
	builder.add_blob(Vector3(0.36 * side, 1.12, 0.0), Vector3(0.12, 0.1, 0.12), shaded_bone, 6)
	builder.add_box(Vector3(0.38 * side, 0.95, 0.02), Vector3(0.09, 0.28, 0.09), bone)
	builder.add_box(
		Vector3(0.38 * side, 0.79, 0.14), Vector3(0.08, 0.08, 0.3), bone, Vector3(-10.0, 0.0, 0.0)
	)
	builder.add_box(Vector3(0.38 * side, 0.81, 0.32), Vector3(0.13, 0.12, 0.12), shaded_bone)
	builder.stop_swinging()


func _add_equipment(builder: RefCounted) -> void:
	builder.swing_from(SHOULDER_HEIGHT, -ARM_SWING)
	var tilt := Vector3(50.0, 0.0, 0.0)
	builder.add_box(Vector3(0.38, 0.8, 0.31), Vector3(0.06, 0.26, 0.06), GRIP, tilt)
	builder.add_box(Vector3(0.38, 0.9, 0.43), Vector3(0.24, 0.05, 0.09), GRIP, tilt)
	builder.add_tapered_box(Vector3(0.38, 1.12, 0.69), Vector3(0.13, 0.62, 0.04), 0.5, BLADE, tilt)
	builder.stop_swinging()
