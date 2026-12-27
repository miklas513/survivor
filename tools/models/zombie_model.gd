extends RefCounted

const SKIN := Color(0.6, 0.72, 0.5)
const DARK_SKIN := Color(0.43, 0.54, 0.38)
const SHIRT := Color(0.3, 0.38, 0.58)
const TROUSERS := Color(0.32, 0.24, 0.22)
const WOUND := Color(0.72, 0.16, 0.18)
const BRAIN := Color(0.94, 0.5, 0.56)
const EYE := Color(1.0, 0.3, 0.18)
const MOUTH := Color(0.16, 0.08, 0.1)
const BONE := Color(0.92, 0.88, 0.76)

const HIP_HEIGHT := 0.78
const SHOULDER_HEIGHT := 1.44
const LEG_SWING := 0.45
const ARM_SWING := 0.14


func build(builder: RefCounted) -> void:
	for side in [-1.0, 1.0]:
		_add_leg(builder, side)
	builder.bob_with_steps()
	_add_torso(builder)
	_add_head(builder)
	for side in [-1.0, 1.0]:
		_add_reaching_arm(builder, side)


func _add_leg(builder: RefCounted, side: float) -> void:
	builder.swing_from(HIP_HEIGHT, LEG_SWING * side)
	builder.add_box(Vector3(0.19 * side, 0.52, 0.0), Vector3(0.26, 0.56, 0.28), TROUSERS)
	builder.add_box(Vector3(0.19 * side, 0.2, 0.0), Vector3(0.18, 0.2, 0.2), DARK_SKIN)
	builder.add_box(Vector3(0.19 * side, 0.06, 0.07), Vector3(0.24, 0.12, 0.4), DARK_SKIN)
	builder.stop_swinging()


func _add_torso(builder: RefCounted) -> void:
	var hunch := Vector3(10.0, 0.0, 0.0)
	builder.add_tapered_box(Vector3(0.0, 1.15, 0.03), Vector3(0.6, 0.76, 0.42), 1.25, SHIRT, hunch)
	builder.add_box(Vector3(0.13, 1.08, 0.24), Vector3(0.26, 0.3, 0.06), WOUND, hunch)
	for rib in 2:
		builder.add_box(Vector3(0.13, 1.02 + 0.12 * rib, 0.28), Vector3(0.24, 0.05, 0.05), BONE, hunch)


func _add_head(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 1.84, 0.14), Vector3(0.3, 0.31, 0.3), SKIN)
	builder.add_blob(Vector3(-0.09, 2.08, 0.1), Vector3(0.18, 0.1, 0.18), BRAIN, 6)
	builder.add_box(Vector3(0.0, 1.68, 0.38), Vector3(0.24, 0.12, 0.1), MOUTH)
	builder.add_box(Vector3(0.05, 1.72, 0.43), Vector3(0.06, 0.05, 0.03), BONE)
	builder.add_box(Vector3(0.12, 1.9, 0.39), Vector3(0.14, 0.12, 0.08), builder.glowing(EYE))
	builder.add_box(Vector3(-0.12, 1.88, 0.39), Vector3(0.09, 0.07, 0.08), builder.glowing(EYE))


func _add_reaching_arm(builder: RefCounted, side: float) -> void:
	builder.swing_from(SHOULDER_HEIGHT, ARM_SWING * side)
	builder.add_box(Vector3(0.47 * side, 1.4, 0.18), Vector3(0.22, 0.24, 0.42), SHIRT)
	builder.add_box(Vector3(0.47 * side, 1.4, 0.56), Vector3(0.15, 0.16, 0.42), SKIN)
	builder.add_box(Vector3(0.47 * side, 1.36, 0.82), Vector3(0.19, 0.08, 0.18), DARK_SKIN)
	builder.stop_swinging()
