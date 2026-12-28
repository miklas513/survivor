extends RefCounted

const SIZE := 1.65
const HIP_HEIGHT := 0.7
const SHOULDER_HEIGHT := 1.42
const LEG_SWING := 0.5
const ARM_SWING := 0.35
const SUIT := Color(0.14, 0.12, 0.2)
const DARK_SUIT := Color(0.08, 0.07, 0.12)
const VEST := Color(0.56, 0.08, 0.16)
const LINING := Color(0.7, 0.08, 0.14)
const SKIN := Color(0.84, 0.82, 0.88)
const HAIR := Color(0.1, 0.08, 0.13)
const GOLD := Color(1.0, 0.78, 0.3)
const BLOOD := Color(1.0, 0.16, 0.2)
const FANG := Color(1.0, 1.0, 0.97)


func build(builder: RefCounted) -> void:
	builder.scale_everything(SIZE)
	for side in [-1.0, 1.0]:
		builder.swing_from(HIP_HEIGHT, LEG_SWING * side)
		builder.add_tapered_box(Vector3(0.15 * side, 0.42, 0.0), Vector3(0.19, 0.6, 0.22), 1.15, SUIT)
		builder.add_box(Vector3(0.15 * side, 0.07, 0.07), Vector3(0.18, 0.14, 0.38), DARK_SUIT)
		builder.stop_swinging()
	builder.bob_with_steps()
	_add_torso(builder)
	_add_cape(builder)
	_add_head(builder)
	for side in [-1.0, 1.0]:
		_add_arm(builder, side)


func _add_torso(builder: RefCounted) -> void:
	builder.add_tapered_box(Vector3(0.0, 1.06, 0.0), Vector3(0.42, 0.76, 0.32), 1.3, SUIT)
	builder.add_tapered_box(Vector3(0.0, 1.08, 0.16), Vector3(0.24, 0.6, 0.07), 1.2, VEST)
	builder.add_box(Vector3(0.0, 1.38, 0.2), Vector3(0.16, 0.16, 0.08), SKIN)
	builder.add_gem(Vector3(0.0, 1.3, 0.25), 0.07, 0.2, builder.glowing(BLOOD), 4)
	builder.add_box(Vector3(0.0, 0.76, 0.0), Vector3(0.45, 0.07, 0.35), GOLD)


func _add_cape(builder: RefCounted) -> void:
	builder.add_tapered_box(Vector3(0.0, 0.8, -0.28), Vector3(1.3, 1.44, 0.07), 0.5, DARK_SUIT, Vector3(12.0, 0.0, 0.0))
	builder.add_tapered_box(Vector3(0.0, 0.82, -0.23), Vector3(1.18, 1.36, 0.05), 0.5, LINING, Vector3(12.0, 0.0, 0.0))
	for side in [-1.0, 1.0]:
		builder.add_tapered_box(Vector3(0.24 * side, 1.66, -0.12), Vector3(0.3, 0.56, 0.08), 0.35, LINING, Vector3(0.0, -34.0 * side, -20.0 * side))
		builder.add_tapered_box(Vector3(0.26 * side, 1.66, -0.17), Vector3(0.32, 0.6, 0.06), 0.35, DARK_SUIT, Vector3(0.0, -34.0 * side, -20.0 * side))
		for point in 3:
			builder.add_cone(Vector3((0.18 + 0.2 * point) * side, 0.18, -0.44), 0.11, 0.26, DARK_SUIT, Vector3(180.0, 0.0, 0.0), 4)


func _add_head(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 1.74, 0.05), Vector3(0.21, 0.26, 0.22), SKIN, 8)
	builder.add_blob(Vector3(0.0, 1.86, -0.03), Vector3(0.24, 0.2, 0.24), HAIR, 8)
	builder.add_cone(Vector3(0.0, 1.87, 0.22), 0.08, 0.2, HAIR, Vector3(160.0, 0.0, 0.0), 4)
	for side in [-1.0, 1.0]:
		builder.add_box(Vector3(0.09 * side, 1.76, 0.25), Vector3(0.09, 0.05, 0.04), builder.glowing(BLOOD), Vector3(0.0, 0.0, 14.0 * side))
		builder.add_cone(Vector3(0.24 * side, 1.8, 0.02), 0.06, 0.24, SKIN, Vector3(0.0, 0.0, -34.0 * side), 4)
		builder.add_cone(Vector3(0.045 * side, 1.58, 0.25), 0.02, 0.1, FANG, Vector3(180.0, 0.0, 0.0), 4)


func _add_arm(builder: RefCounted, side: float) -> void:
	builder.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side)
	builder.add_tapered_box(Vector3(0.4 * side, 1.2, 0.08), Vector3(0.18, 0.5, 0.2), 1.1, SUIT, Vector3(-18.0, 0.0, 0.0))
	builder.add_box(Vector3(0.42 * side, 0.98, 0.26), Vector3(0.17, 0.17, 0.32), SUIT)
	builder.add_box(Vector3(0.42 * side, 0.98, 0.44), Vector3(0.19, 0.19, 0.06), GOLD)
	for finger in 3:
		builder.add_cone(Vector3((0.36 + 0.06 * finger) * side, 1.0, 0.6), 0.03, 0.3, SKIN, Vector3(78.0, 0.0, 0.0), 4)
	builder.stop_swinging()
