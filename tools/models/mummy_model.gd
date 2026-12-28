extends RefCounted

const HIP_HEIGHT := 0.72
const SHOULDER_HEIGHT := 1.4
const LEG_SWING := 0.42
const ARM_SWING := 0.16
const CLOTH := Color(0.86, 0.78, 0.58)
const SHADED_CLOTH := Color(0.66, 0.56, 0.4)
const GAP := Color(0.18, 0.14, 0.12)

var _glow: Color
var _size: float


func _init(glow: Color, size: float) -> void:
	_glow = glow
	_size = size


func build(builder: RefCounted) -> void:
	builder.scale_everything(_size)
	for side in [-1.0, 1.0]:
		builder.swing_from(HIP_HEIGHT, LEG_SWING * side)
		for band in 4:
			var color := CLOTH if band % 2 == 0 else SHADED_CLOTH
			builder.add_box(Vector3(0.17 * side, 0.12 + 0.17 * band, 0.0), Vector3(0.24 - 0.01 * band, 0.15, 0.25), color, Vector3(0.0, 0.0, 7.0 * side))
		builder.add_box(Vector3(0.17 * side, 0.05, 0.1), Vector3(0.22, 0.1, 0.34), SHADED_CLOTH)
		builder.stop_swinging()
	builder.bob_with_steps()
	_add_torso(builder)
	_add_head(builder)
	for side in [-1.0, 1.0]:
		_add_arm(builder, side)


func _add_torso(builder: RefCounted) -> void:
	builder.add_box(Vector3(0.0, 1.06, 0.0), Vector3(0.44, 0.68, 0.3), GAP)
	for band in 5:
		var color := CLOTH if band % 2 == 0 else SHADED_CLOTH
		var tilt := 7.0 if band % 2 == 0 else -6.0
		builder.add_box(Vector3(0.0, 0.78 + 0.145 * band, 0.0), Vector3(0.5 + 0.045 * band, 0.13, 0.36), color, Vector3(0.0, 0.0, tilt))
	builder.add_box(Vector3(0.24, 0.62, 0.17), Vector3(0.09, 0.42, 0.04), CLOTH, Vector3(0.0, 0.0, 8.0))


func _add_head(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 1.76, 0.03), Vector3(0.26, 0.29, 0.27), CLOTH, 8)
	builder.add_box(Vector3(0.0, 1.8, 0.2), Vector3(0.4, 0.11, 0.18), GAP)
	builder.add_box(Vector3(0.0, 1.66, 0.13), Vector3(0.44, 0.08, 0.32), SHADED_CLOTH, Vector3(0.0, 0.0, -8.0))
	builder.add_box(Vector3(0.0, 1.95, 0.05), Vector3(0.4, 0.08, 0.38), SHADED_CLOTH, Vector3(0.0, 0.0, 9.0))
	for side in [-1.0, 1.0]:
		builder.add_box(Vector3(0.1 * side, 1.8, 0.29), Vector3(0.09, 0.07, 0.04), builder.glowing(_glow))


func _add_arm(builder: RefCounted, side: float) -> void:
	builder.swing_from(SHOULDER_HEIGHT, ARM_SWING * side)
	for band in 4:
		var color := CLOTH if band % 2 == 0 else SHADED_CLOTH
		builder.add_box(Vector3(0.42 * side, 1.4, 0.02 + 0.17 * band), Vector3(0.2, 0.2, 0.15), color, Vector3(0.0, 0.0, 9.0))
	builder.add_box(Vector3(0.42 * side, 1.36, 0.72), Vector3(0.17, 0.1, 0.18), GAP)
	builder.add_box(Vector3(0.42 * side, 1.12, 0.36), Vector3(0.08, 0.38, 0.04), CLOTH)
	builder.stop_swinging()
