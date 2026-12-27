extends RefCounted

const HIP_HEIGHT := 0.62
const SHOULDER_HEIGHT := 1.42
const LEG_SWING := 0.5
const ARM_SWING := 0.55
const FACE := Color(0.36, 0.5, 0.66)
const EYE := Color(0.35, 0.9, 1.0)
const TOOTH := Color(0.98, 0.96, 0.9)
const HORN := Color(0.4, 0.36, 0.42)

var _fur: Color
var _shade: Color
var _size: float
var _horn_length: float


func _init(fur: Color, shade: Color, size: float, horn_length: float) -> void:
	_fur = fur
	_shade = shade
	_size = size
	_horn_length = horn_length


func build(builder: RefCounted) -> void:
	builder.scale_everything(_size)
	for side in [-1.0, 1.0]:
		builder.swing_from(HIP_HEIGHT, LEG_SWING * side)
		builder.add_blob(Vector3(0.24 * side, 0.36, 0.0), Vector3(0.22, 0.36, 0.24), _shade, 7)
		builder.add_blob(Vector3(0.25 * side, 0.1, 0.1), Vector3(0.21, 0.12, 0.3), FACE, 6)
		builder.stop_swinging()
	builder.bob_with_steps()
	builder.add_blob(Vector3(0.0, 0.86, 0.0), Vector3(0.48, 0.4, 0.4), _shade, 8)
	builder.add_blob(Vector3(0.0, 1.26, 0.02), Vector3(0.6, 0.44, 0.46), _fur, 8)
	_add_mane(builder)
	_add_head(builder)
	for side in [-1.0, 1.0]:
		_add_arm(builder, side)


func _add_mane(builder: RefCounted) -> void:
	for tuft in 7:
		var angle := TAU * tuft / 7.0
		var place := Vector3(sin(angle) * 0.44, 1.46, cos(angle) * 0.34)
		var lean := Vector3(rad_to_deg(cos(angle)) * 1.9, 0.0, -rad_to_deg(sin(angle)) * 1.9)
		builder.add_cone(place, 0.17, 0.36, _shade if tuft % 2 == 0 else _fur, lean, 5)


func _add_head(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 1.74, 0.2), Vector3(0.32, 0.31, 0.3), _fur, 8)
	builder.add_blob(Vector3(0.0, 1.68, 0.38), Vector3(0.22, 0.2, 0.16), FACE, 7)
	for side in [-1.0, 1.0]:
		builder.add_box(Vector3(0.1 * side, 1.76, 0.51), Vector3(0.1, 0.07, 0.06), builder.glowing(EYE))
		builder.add_cone(Vector3(0.09 * side, 1.61, 0.52), 0.035, 0.14, TOOTH, Vector3.ZERO, 4)
		var lean := Vector3(0.0, 0.0, -52.0 * side)
		builder.add_cone(Vector3(0.38 * side, 1.94, 0.14), 0.09, _horn_length, HORN, lean, 5)


func _add_arm(builder: RefCounted, side: float) -> void:
	builder.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side)
	builder.add_blob(Vector3(0.66 * side, 1.12, 0.06), Vector3(0.2, 0.36, 0.22), _fur, 7)
	builder.add_blob(Vector3(0.72 * side, 0.7, 0.16), Vector3(0.21, 0.28, 0.23), _shade, 7)
	for claw in 3:
		var place := Vector3((0.62 + 0.1 * claw) * side, 0.42, 0.24)
		builder.add_cone(place, 0.035, 0.18, TOOTH, Vector3(180.0, 0.0, 0.0), 4)
	builder.stop_swinging()
