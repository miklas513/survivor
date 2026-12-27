extends RefCounted

const HIP_HEIGHT := 0.7
const SHOULDER_HEIGHT := 1.4
const LEG_SWING := 0.5
const ARM_SWING := 0.4
const DARK_FACE := Color(0.06, 0.05, 0.09)

var _armor: Color
var _shade: Color
var _glow: Color
var _size: float


func _init(armor: Color, shade: Color, glow: Color, size: float) -> void:
	_armor = armor
	_shade = shade
	_glow = glow
	_size = size


func build(builder: RefCounted) -> void:
	builder.scale_everything(_size)
	for side in [-1.0, 1.0]:
		builder.swing_from(HIP_HEIGHT, LEG_SWING * side)
		builder.add_tapered_box(Vector3(0.18 * side, 0.4, 0.0), Vector3(0.24, 0.62, 0.28), 1.1, _shade)
		builder.add_box(Vector3(0.18 * side, 0.1, 0.06), Vector3(0.26, 0.2, 0.4), _armor)
		builder.stop_swinging()
	builder.bob_with_steps()
	_add_torso(builder)
	_add_helmet(builder)
	_add_shield_arm(builder)
	_add_sword_arm(builder)


func _add_torso(builder: RefCounted) -> void:
	builder.add_tapered_box(Vector3(0.0, 0.8, 0.0), Vector3(0.6, 0.32, 0.42), 0.85, _shade)
	builder.add_tapered_box(Vector3(0.0, 1.18, 0.0), Vector3(0.6, 0.54, 0.44), 1.25, _armor)
	builder.add_gem(Vector3(0.0, 1.22, 0.29), 0.1, 0.28, builder.glowing(_glow), 4)
	for side in [-1.0, 1.0]:
		builder.add_blob(Vector3(0.45 * side, 1.46, 0.0), Vector3(0.25, 0.19, 0.27), _armor, 6)
		var lean := Vector3(0.0, 0.0, -32.0 * side)
		builder.add_cone(Vector3(0.52 * side, 1.7, 0.0), 0.09, 0.4, builder.glowing(_glow), lean, 4)


func _add_helmet(builder: RefCounted) -> void:
	builder.add_tapered_box(Vector3(0.0, 1.72, 0.04), Vector3(0.38, 0.42, 0.4), 0.8, _armor)
	builder.add_box(Vector3(0.0, 1.71, 0.22), Vector3(0.28, 0.13, 0.08), DARK_FACE)
	for side in [-1.0, 1.0]:
		builder.add_box(Vector3(0.075 * side, 1.72, 0.26), Vector3(0.08, 0.05, 0.03), builder.glowing(_glow))
		var lean := Vector3(-12.0, 0.0, -34.0 * side)
		builder.add_cone(Vector3(0.25 * side, 2.02, 0.0), 0.07, 0.44, _shade, lean, 5)


func _add_shield_arm(builder: RefCounted) -> void:
	builder.swing_from(SHOULDER_HEIGHT, ARM_SWING * 0.4)
	builder.add_box(Vector3(-0.52, 1.1, 0.12), Vector3(0.2, 0.52, 0.22), _shade)
	builder.add_tapered_box(Vector3(-0.6, 1.0, 0.36), Vector3(0.5, 0.74, 0.09), 1.2, _armor)
	builder.add_gem(Vector3(-0.6, 1.02, 0.42), 0.1, 0.34, builder.glowing(_glow), 4)
	builder.stop_swinging()


func _add_sword_arm(builder: RefCounted) -> void:
	builder.swing_from(SHOULDER_HEIGHT, -ARM_SWING)
	builder.add_box(Vector3(0.52, 1.1, 0.1), Vector3(0.2, 0.52, 0.22), _shade)
	builder.add_box(Vector3(0.54, 0.88, 0.32), Vector3(0.36, 0.08, 0.1), _armor)
	builder.add_tapered_box(Vector3(0.54, 0.98, 0.86), Vector3(0.16, 1.05, 0.06), 0.35, builder.glowing(_glow), Vector3(82.0, 0.0, 0.0))
	builder.stop_swinging()
