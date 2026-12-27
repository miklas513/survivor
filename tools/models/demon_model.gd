extends RefCounted

const HIP_HEIGHT := 0.68
const SHOULDER_HEIGHT := 1.38
const LEG_SWING := 0.55
const ARM_SWING := 0.5
const HORN := Color(0.2, 0.15, 0.17)
const CLAW := Color(0.95, 0.88, 0.76)
const WING_BONES := 3

var _skin: Color
var _shade: Color
var _glow: Color
var _size: float
var _bulk: float
var _wing_length: float


func _init(
	skin: Color, shade: Color, glow: Color, size: float, bulk: float, wing_length: float
) -> void:
	_skin = skin
	_shade = shade
	_glow = glow
	_size = size
	_bulk = bulk
	_wing_length = wing_length


func build(builder: RefCounted) -> void:
	builder.scale_everything(_size)
	for side in [-1.0, 1.0]:
		_add_leg(builder, side)
	builder.bob_with_steps()
	_add_torso(builder)
	_add_head(builder)
	for side in [-1.0, 1.0]:
		_add_arm(builder, side)
		if _wing_length > 0.0:
			_add_wing(builder, side)


func _add_leg(builder: RefCounted, side: float) -> void:
	builder.swing_from(HIP_HEIGHT, LEG_SWING * side)
	builder.add_blob(Vector3(0.2 * side * _bulk, 0.48, 0.02), Vector3(0.17 * _bulk, 0.26, 0.19), _shade, 6)
	builder.add_tapered_box(Vector3(0.21 * side * _bulk, 0.22, -0.05), Vector3(0.13, 0.36, 0.15), 1.2, _skin)
	builder.add_box(Vector3(0.21 * side * _bulk, 0.06, 0.05), Vector3(0.18, 0.12, 0.28), HORN)
	builder.stop_swinging()


func _add_torso(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 0.8, 0.0), Vector3(0.32 * _bulk, 0.26, 0.27), _shade, 7)
	builder.add_blob(Vector3(0.0, 1.18, 0.02), Vector3(0.44 * _bulk, 0.36, 0.33), _skin, 7)
	builder.add_box(Vector3(0.0, 1.2, 0.33), Vector3(0.08, 0.36, 0.05), builder.glowing(_glow))
	for side in [-1.0, 1.0]:
		var turn := Vector3(0.0, 0.0, 34.0 * side)
		builder.add_box(Vector3(0.14 * side * _bulk, 1.16, 0.31), Vector3(0.2, 0.05, 0.05), builder.glowing(_glow), turn)
	builder.add_cone(Vector3(0.0, 0.62, -0.46), 0.09, 0.72, _shade, Vector3(-118.0, 0.0, 0.0), 5)


func _add_head(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 1.66, 0.1), Vector3(0.25, 0.25, 0.25), _skin, 7)
	builder.add_tapered_box(Vector3(0.0, 1.55, 0.27), Vector3(0.28, 0.16, 0.18), 0.85, _shade)
	for side in [-1.0, 1.0]:
		builder.add_box(Vector3(0.1 * side, 1.7, 0.32), Vector3(0.1, 0.06, 0.06), builder.glowing(_glow), Vector3(0.0, 0.0, 16.0 * side))
		builder.add_cone(Vector3(0.24 * side, 1.92, 0.06), 0.08, 0.42, HORN, Vector3(14.0, 0.0, -38.0 * side), 5)
		builder.add_cone(Vector3(0.37 * side, 2.14, 0.13), 0.05, 0.28, HORN, Vector3(18.0, 0.0, 8.0 * side), 5)
		builder.add_cone(Vector3(0.07 * side, 1.47, 0.37), 0.025, 0.1, CLAW, Vector3(180.0, 0.0, 0.0), 4)


func _add_arm(builder: RefCounted, side: float) -> void:
	var reach := 0.5 * _bulk
	builder.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side)
	builder.add_blob(Vector3(reach * side, 1.16, 0.04), Vector3(0.16 * _bulk, 0.3, 0.17), _skin, 6)
	builder.add_blob(Vector3((reach + 0.04) * side, 0.82, 0.14), Vector3(0.15 * _bulk, 0.22, 0.17), _shade, 6)
	for claw in 3:
		var place := Vector3((reach - 0.05 + 0.08 * claw) * side, 0.58, 0.22)
		builder.add_cone(place, 0.03, 0.16, CLAW, Vector3(180.0, 0.0, 0.0), 4)
	builder.stop_swinging()


func _add_wing(builder: RefCounted, side: float) -> void:
	builder.flap_from(SHOULDER_HEIGHT, 0.18)
	var spar := Vector3((0.2 + _wing_length * 0.5) * side, 1.62, -0.34)
	builder.add_box(spar, Vector3(_wing_length, 0.08, 0.08), HORN, Vector3(0.0, 0.0, 24.0 * side))
	for bone in WING_BONES:
		var share := (bone + 0.5) / WING_BONES
		var length := _wing_length * (0.95 - 0.2 * bone)
		var place := Vector3((0.2 + _wing_length * share) * side, 1.46 + 0.4 * _wing_length * share - length * 0.42, -0.38)
		builder.add_tapered_box(place, Vector3(_wing_length / WING_BONES, length, 0.05), 1.0, _shade, Vector3(180.0, 0.0, 0.0))
		builder.add_cone(place + Vector3.DOWN * (length * 0.5 + 0.1), _wing_length / 7.0, 0.24, _shade, Vector3(180.0, 0.0, 0.0), 4)
	builder.stop_flapping()
