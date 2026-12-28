extends RefCounted

const HIP_HEIGHT := 0.7
const SHOULDER_HEIGHT := 1.6
const LEG_SWING := 0.45
const ARM_SWING := 0.45

var _bark: Color
var _dark_bark: Color
var _leaf: Color
var _glow: Color
var _size: float


func _init(bark: Color, dark_bark: Color, leaf: Color, glow: Color, size: float) -> void:
	_bark = bark
	_dark_bark = dark_bark
	_leaf = leaf
	_glow = glow
	_size = size


func build(builder: RefCounted) -> void:
	builder.scale_everything(_size)
	for side in [-1.0, 1.0]:
		builder.swing_from(HIP_HEIGHT, LEG_SWING * side)
		builder.add_tapered_box(Vector3(0.24 * side, 0.38, 0.0), Vector3(0.34, 0.76, 0.34), 0.7, _dark_bark)
		for toe in [-1.0, 0.0, 1.0]:
			var place := Vector3(0.26 * side + 0.13 * toe, 0.08, 0.24)
			builder.add_cone(place, 0.08, 0.4, _bark, Vector3(82.0, 16.0 * toe, 0.0), 4)
		builder.stop_swinging()
	builder.bob_with_steps()
	_add_trunk(builder)
	_add_crown(builder)
	for side in [-1.0, 1.0]:
		_add_arm(builder, side)


func _add_trunk(builder: RefCounted) -> void:
	builder.add_tapered_box(Vector3(0.0, 1.16, 0.0), Vector3(0.62, 1.1, 0.54), 1.2, _bark, Vector3(0.0, 12.0, 0.0))
	builder.add_tapered_box(Vector3(0.0, 1.1, 0.0), Vector3(0.6, 0.9, 0.56), 0.9, _dark_bark, Vector3(0.0, 48.0, 0.0))
	builder.add_box(Vector3(0.0, 1.2, 0.36), Vector3(0.32, 0.1, 0.08), builder.glowing(_glow))
	for side in [-1.0, 1.0]:
		builder.add_box(Vector3(0.15 * side, 1.5, 0.37), Vector3(0.15, 0.1, 0.08), builder.glowing(_glow), Vector3(0.0, 0.0, 22.0 * side))
		builder.add_blob(Vector3(0.36 * side, 1.62, 0.0), Vector3(0.28, 0.2, 0.3), _leaf, 6)


func _add_crown(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 1.98, -0.06), Vector3(0.52, 0.34, 0.48), _leaf, 7)
	builder.add_blob(Vector3(0.28, 2.2, -0.16), Vector3(0.32, 0.24, 0.3), _leaf.lightened(0.12), 6)
	for side in [-1.0, 1.0]:
		builder.add_cone(Vector3(0.4 * side, 2.36, 0.0), 0.08, 0.72, _dark_bark, Vector3(0.0, 0.0, -28.0 * side), 5)
		builder.add_cone(Vector3(0.6 * side, 2.34, 0.04), 0.05, 0.4, _bark, Vector3(0.0, 0.0, -66.0 * side), 4)


func _add_arm(builder: RefCounted, side: float) -> void:
	builder.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side)
	builder.add_tapered_box(Vector3(0.6 * side, 1.28, 0.04), Vector3(0.24, 0.74, 0.26), 0.8, _dark_bark, Vector3(0.0, 0.0, 12.0 * side))
	builder.add_tapered_box(Vector3(0.7 * side, 0.76, 0.14), Vector3(0.36, 0.5, 0.36), 0.7, _bark)
	for finger in [-1.0, 0.0, 1.0]:
		builder.add_cone(Vector3(0.7 * side + 0.13 * finger, 0.42, 0.18), 0.06, 0.34, _dark_bark, Vector3(180.0, 0.0, 0.0), 4)
	builder.stop_swinging()
