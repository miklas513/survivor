extends RefCounted

const FLIGHT_HEIGHT := 1.1
const SHOULDER_HEIGHT := 1.3
const ARM_SWING := 0.3
const TAIL_PIECES := 5
const DARK_FACE := Color(0.05, 0.05, 0.1)

var _cloth: Color
var _shade: Color
var _glow: Color
var _size: float


func _init(cloth: Color, shade: Color, glow: Color, size: float) -> void:
	_cloth = cloth
	_shade = shade
	_glow = glow
	_size = size


func build(builder: RefCounted) -> void:
	builder.scale_everything(_size)
	builder.bob_with_steps()
	builder.add_blob(Vector3(0.0, 1.62, 0.02), Vector3(0.32, 0.34, 0.32), _cloth, 8)
	builder.add_blob(Vector3(0.0, 1.58, 0.18), Vector3(0.22, 0.24, 0.17), DARK_FACE, 7)
	builder.add_tapered_box(Vector3(0.0, FLIGHT_HEIGHT, 0.0), Vector3(0.74, 0.7, 0.5), 0.62, _cloth)
	for piece in TAIL_PIECES:
		var share := piece / float(TAIL_PIECES - 1) - 0.5
		var length := 0.62 - 0.4 * absf(share)
		builder.add_cone(Vector3(share * 0.62, 0.78 - length * 0.5, -0.06), 0.13, length, _shade, Vector3(166.0, 0.0, 14.0 * share), 5)
	for side in [-1.0, 1.0]:
		builder.add_box(Vector3(0.1 * side, 1.64, 0.33), Vector3(0.09, 0.11, 0.04), builder.glowing(_glow))
		builder.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side)
		builder.add_tapered_box(Vector3(0.42 * side, 1.24, 0.24), Vector3(0.2, 0.5, 0.2), 0.7, _cloth, Vector3(-62.0, 0.0, 0.0))
		builder.add_cone(Vector3(0.42 * side, 1.12, 0.54), 0.08, 0.3, _shade, Vector3(110.0, 0.0, 0.0), 4)
		builder.stop_swinging()
	builder.add_box(Vector3(0.0, 1.47, 0.34), Vector3(0.12, 0.07, 0.03), builder.glowing(_glow))
