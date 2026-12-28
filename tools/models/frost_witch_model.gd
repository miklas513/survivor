extends RefCounted

const DRESS := Color(0.32, 0.6, 0.9)
const DEEP_DRESS := Color(0.17, 0.33, 0.66)
const FUR := Color(0.94, 0.97, 1.0)
const SKIN := Color(0.88, 0.86, 0.94)
const HAIR := Color(0.86, 0.95, 1.0)
const EYE := Color(0.1, 0.25, 0.5)
const BOOT := Color(0.2, 0.24, 0.42)
const SILVER := Color(0.76, 0.84, 0.94)
const ICE := Color(0.45, 0.9, 1.0)

const HIP_HEIGHT := 0.45
const SHOULDER_HEIGHT := 1.12
const LEG_SWING := 0.7
const ARM_SWING := 0.5


func build(builder: RefCounted) -> void:
	for side in [-1.0, 1.0]:
		_add_boot(builder, side)
	builder.bob_with_steps()
	_add_dress(builder)
	_add_head(builder)
	_add_crown(builder)
	for side in [-1.0, 1.0]:
		_add_arm(builder, side)
	_add_wand(builder)


func _add_boot(builder: RefCounted, side: float) -> void:
	builder.swing_from(HIP_HEIGHT, LEG_SWING * side)
	builder.add_box(Vector3(0.13 * side, 0.08, 0.05), Vector3(0.17, 0.16, 0.3), BOOT)
	builder.stop_swinging()


func _add_dress(builder: RefCounted) -> void:
	builder.add_tapered_box(Vector3(0.0, 0.46, 0.0), Vector3(0.84, 0.68, 0.72), 0.48, DRESS)
	builder.add_blob(Vector3(0.0, 0.16, 0.0), Vector3(0.52, 0.08, 0.46), FUR, 10)
	builder.add_tapered_box(Vector3(0.0, 0.48, 0.24), Vector3(0.3, 0.62, 0.1), 0.6, DEEP_DRESS, Vector3(-13.0, 0.0, 0.0))
	builder.add_tapered_box(Vector3(0.0, 0.97, 0.0), Vector3(0.36, 0.4, 0.3), 1.2, DRESS)
	builder.add_box(Vector3(0.0, 0.8, 0.0), Vector3(0.42, 0.07, 0.36), SILVER)
	builder.add_gem(Vector3(0.0, 0.81, 0.2), 0.06, 0.16, builder.glowing(ICE), 4)
	builder.add_tapered_box(Vector3(0.0, 0.68, -0.25), Vector3(0.8, 0.98, 0.06), 0.55, DEEP_DRESS, Vector3(11.0, 0.0, 0.0))
	builder.add_blob(Vector3(0.0, 1.21, 0.0), Vector3(0.38, 0.13, 0.32), FUR, 10)


func _add_head(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 1.47, 0.04), Vector3(0.24, 0.25, 0.24), SKIN)
	builder.add_blob(Vector3(0.0, 1.55, -0.05), Vector3(0.29, 0.25, 0.27), HAIR)
	builder.add_tapered_box(Vector3(0.0, 1.22, -0.27), Vector3(0.24, 0.7, 0.12), 2.0, HAIR, Vector3(8.0, 0.0, 0.0))
	for side in [-1.0, 1.0]:
		builder.add_box(Vector3(0.1 * side, 1.48, 0.26), Vector3(0.07, 0.08, 0.04), EYE)
		builder.add_cone(Vector3(0.25 * side, 1.3, 0.1), 0.08, 0.5, HAIR, Vector3(180.0, 0.0, 0.0), 5)


func _add_crown(builder: RefCounted) -> void:
	builder.add_box(Vector3(0.0, 1.66, 0.12), Vector3(0.44, 0.06, 0.26), SILVER)
	for step in [-2.0, -1.0, 0.0, 1.0, 2.0]:
		var height := 0.42 - 0.08 * absf(step)
		var place := Vector3(0.1 * step, 1.68 + height * 0.5, 0.2 - 0.03 * absf(step))
		builder.add_cone(place, 0.055, height, builder.glowing(ICE), Vector3(0.0, 0.0, -8.0 * step), 4)


func _add_arm(builder: RefCounted, side: float) -> void:
	builder.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side)
	builder.add_tapered_box(Vector3(0.33 * side, 0.94, 0.05), Vector3(0.24, 0.38, 0.24), 0.55, DRESS, Vector3(-20.0, 0.0, 0.0))
	builder.add_blob(Vector3(0.33 * side, 0.79, 0.12), Vector3(0.15, 0.06, 0.15), FUR, 6)
	builder.add_box(Vector3(0.33 * side, 0.72, 0.18), Vector3(0.1, 0.13, 0.12), SKIN)
	builder.stop_swinging()


func _add_wand(builder: RefCounted) -> void:
	builder.swing_from(SHOULDER_HEIGHT, -ARM_SWING * 0.35)
	builder.add_box(Vector3(0.38, 0.92, 0.27), Vector3(0.05, 1.35, 0.05), SILVER, Vector3(5.0, 0.0, 0.0))
	builder.add_gem(Vector3(0.38, 1.76, 0.33), 0.13, 0.42, builder.glowing(ICE), 6)
	for turn in [45.0, -45.0]:
		builder.add_box(Vector3(0.38, 1.7, 0.33), Vector3(0.44, 0.05, 0.05), builder.glowing(ICE), Vector3(0.0, 0.0, turn))
	builder.stop_swinging()
