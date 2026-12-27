extends RefCounted

const LEG_PAIRS := 4
const HIP_HEIGHT := 0.55
const LEG_SWING := 0.55
const EYE := Color(1.0, 0.35, 0.3)
const FANG := Color(0.95, 0.9, 0.84)

var _shell: Color
var _shade: Color
var _crystal: Color
var _size: float


func _init(shell: Color, shade: Color, crystal: Color, size: float) -> void:
	_shell = shell
	_shade = shade
	_crystal = crystal
	_size = size


func build(builder: RefCounted) -> void:
	builder.scale_everything(_size)
	for pair in LEG_PAIRS:
		for side in [-1.0, 1.0]:
			_add_leg(builder, pair, side)
	builder.bob_with_steps()
	_add_body(builder)
	_add_face(builder)
	_add_shell_crystals(builder)


func _add_leg(builder: RefCounted, pair: int, side: float) -> void:
	var direction := 1.0 if pair % 2 == 0 else -1.0
	var forward := 0.36 - 0.22 * pair
	builder.swing_from(HIP_HEIGHT, LEG_SWING * side * direction)
	builder.add_box(Vector3(0.44 * side, 0.58, forward), Vector3(0.5, 0.09, 0.1), _shade, Vector3(0.0, 0.0, 32.0 * side))
	builder.add_box(Vector3(0.74 * side, 0.4, forward * 1.3), Vector3(0.08, 0.66, 0.09), _shell, Vector3(0.0, 0.0, 16.0 * side))
	builder.add_cone(Vector3(0.84 * side, 0.08, forward * 1.35), 0.05, 0.18, _crystal, Vector3(180.0, 0.0, 0.0), 4)
	builder.stop_swinging()


func _add_body(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 0.52, 0.2), Vector3(0.3, 0.22, 0.32), _shell, 7)
	builder.add_blob(Vector3(0.0, 0.62, -0.38), Vector3(0.42, 0.36, 0.46), _shade, 8)


func _add_face(builder: RefCounted) -> void:
	for side in [-1.0, 1.0]:
		builder.add_blob(Vector3(0.12 * side, 0.6, 0.45), Vector3(0.07, 0.07, 0.06), builder.glowing(EYE), 5)
		builder.add_blob(Vector3(0.22 * side, 0.66, 0.36), Vector3(0.05, 0.05, 0.05), builder.glowing(EYE), 5)
		builder.add_cone(Vector3(0.09 * side, 0.36, 0.5), 0.05, 0.22, FANG, Vector3(165.0, 0.0, 0.0), 4)


func _add_shell_crystals(builder: RefCounted) -> void:
	var glow: Color = builder.glowing(_crystal)
	builder.add_cone(Vector3(0.0, 1.06, -0.4), 0.13, 0.5, glow, Vector3(-10.0, 0.0, 0.0), 5)
	builder.add_cone(Vector3(-0.2, 0.98, -0.28), 0.09, 0.34, glow, Vector3(8.0, 0.0, 26.0), 5)
	builder.add_cone(Vector3(0.21, 0.98, -0.32), 0.09, 0.36, glow, Vector3(0.0, 0.0, -28.0), 5)
	builder.add_cone(Vector3(0.05, 0.92, -0.68), 0.09, 0.34, glow, Vector3(-44.0, 0.0, 0.0), 5)
