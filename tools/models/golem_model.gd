extends RefCounted

const HIP_HEIGHT := 0.6
const SHOULDER_HEIGHT := 1.45
const LEG_SWING := 0.5
const ARM_SWING := 0.5
const EYE := Color(1.0, 0.72, 0.2)

var _rock: Color
var _shade: Color
var _crystal: Color
var _size: float
var _crystal_length: float


func _init(rock: Color, shade: Color, crystal: Color, size: float, crystal_length: float) -> void:
	_rock = rock
	_shade = shade
	_crystal = crystal
	_size = size
	_crystal_length = crystal_length


func build(builder: RefCounted) -> void:
	builder.scale_everything(_size)
	for side in [-1.0, 1.0]:
		_add_leg(builder, side)
	builder.bob_with_steps()
	_add_torso(builder)
	_add_head(builder)
	_add_back_crystals(builder)
	for side in [-1.0, 1.0]:
		_add_arm(builder, side)


func _add_leg(builder: RefCounted, side: float) -> void:
	builder.swing_from(HIP_HEIGHT, LEG_SWING * side)
	builder.add_tapered_box(Vector3(0.27 * side, 0.36, 0.0), Vector3(0.36, 0.5, 0.38), 0.8, _shade)
	builder.add_blob(Vector3(0.28 * side, 0.12, 0.06), Vector3(0.26, 0.14, 0.32), _rock, 6)
	builder.stop_swinging()


func _add_torso(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 0.76, 0.0), Vector3(0.44, 0.28, 0.36), _shade, 6)
	builder.add_blob(Vector3(0.0, 1.22, 0.02), Vector3(0.66, 0.46, 0.5), _rock, 7)
	builder.add_blob(Vector3(-0.3, 1.5, -0.05), Vector3(0.38, 0.26, 0.36), _rock, 6)
	builder.add_blob(Vector3(0.32, 1.46, -0.04), Vector3(0.36, 0.26, 0.36), _shade, 6)
	builder.add_gem(Vector3(0.0, 1.2, 0.48), 0.14, 0.36, builder.glowing(_crystal), 5)


func _add_head(builder: RefCounted) -> void:
	builder.add_tapered_box(Vector3(0.0, 1.64, 0.3), Vector3(0.44, 0.34, 0.38), 0.8, _rock)
	builder.add_box(Vector3(0.0, 1.76, 0.44), Vector3(0.46, 0.1, 0.18), _shade)
	builder.add_box(Vector3(0.0, 1.5, 0.42), Vector3(0.36, 0.12, 0.2), _shade)
	for side in [-1.0, 1.0]:
		builder.add_box(Vector3(0.11 * side, 1.66, 0.5), Vector3(0.1, 0.07, 0.05), builder.glowing(EYE))


func _add_back_crystals(builder: RefCounted) -> void:
	var glow: Color = builder.glowing(_crystal)
	builder.add_cone(Vector3(0.0, 1.74, -0.28), 0.14, _crystal_length, glow, Vector3(-28.0, 0.0, 0.0), 5)
	builder.add_cone(Vector3(-0.34, 1.74, -0.16), 0.12, _crystal_length * 0.8, glow, Vector3(-18.0, 0.0, 24.0), 5)
	builder.add_cone(Vector3(0.36, 1.7, -0.14), 0.11, _crystal_length * 0.7, glow, Vector3(-14.0, 0.0, -28.0), 5)


func _add_arm(builder: RefCounted, side: float) -> void:
	builder.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side)
	builder.add_blob(Vector3(0.74 * side, 1.2, 0.06), Vector3(0.21, 0.3, 0.23), _shade, 6)
	builder.add_blob(Vector3(0.8 * side, 0.74, 0.16), Vector3(0.28, 0.34, 0.3), _rock, 6)
	builder.add_cone(Vector3(0.98 * side, 0.94, 0.12), 0.09, _crystal_length * 0.5, builder.glowing(_crystal), Vector3(0.0, 0.0, -50.0 * side), 4)
	builder.stop_swinging()
