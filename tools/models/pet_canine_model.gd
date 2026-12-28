extends RefCounted

const HIP_HEIGHT := 0.4
const LEG_SWING := 0.7
const DARK := Color(0.12, 0.09, 0.1)
const GLINT := Color(1.0, 1.0, 1.0)
const TAIL_DIRECTION := Vector3(0.0, 0.57, -0.82)
const TAIL_ROOT := Vector3(0.0, 0.56, -0.42)
const TAIL_ANGLE := -55.0

var _fur: Color
var _light: Color
var _socks: Color
var _scarf: Color
var _size: float
var _bushiness: float


func _init(fur: Color, light: Color, socks: Color, scarf: Color, size: float, bushiness: float) -> void:
	_fur = fur
	_light = light
	_socks = socks
	_scarf = scarf
	_size = size
	_bushiness = bushiness


func build(builder: RefCounted) -> void:
	builder.scale_everything(_size)
	for side in [-1.0, 1.0]:
		_add_leg(builder, Vector3(0.14 * side, 0.0, 0.26), LEG_SWING * side)
		_add_leg(builder, Vector3(0.14 * side, 0.0, -0.28), -LEG_SWING * side)
	builder.bob_with_steps()
	_add_body(builder)
	_add_head(builder)
	_add_tail(builder)


func _add_leg(builder: RefCounted, place: Vector3, swing: float) -> void:
	builder.swing_from(HIP_HEIGHT, swing)
	builder.add_tapered_box(place + Vector3.UP * 0.27, Vector3(0.12, 0.28, 0.14), 1.2, _fur)
	builder.add_box(place + Vector3(0.0, 0.07, 0.03), Vector3(0.14, 0.14, 0.19), _socks)
	builder.stop_swinging()


func _add_body(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 0.52, -0.02), Vector3(0.25, 0.23, 0.46), _fur, 8)
	builder.add_blob(Vector3(0.0, 0.5, 0.27), Vector3(0.2, 0.22, 0.24), _light, 8)
	builder.add_tapered_box(Vector3(0.0, 0.68, 0.27), Vector3(0.44, 0.13, 0.4), 0.8, _scarf)


func _add_head(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 0.92, 0.38), Vector3(0.3, 0.25, 0.27), _fur, 8)
	builder.add_blob(Vector3(0.0, 0.83, 0.5), Vector3(0.23, 0.15, 0.19), _light, 8)
	builder.add_tapered_box(Vector3(0.0, 0.83, 0.71), Vector3(0.15, 0.12, 0.2), 0.8, _light)
	builder.add_box(Vector3(0.0, 0.88, 0.82), Vector3(0.08, 0.06, 0.05), DARK)
	for side in [-1.0, 1.0]:
		var tilt := Vector3(0.0, 0.0, -14.0 * side)
		builder.add_cone(Vector3(0.19 * side, 1.23, 0.34), 0.13, 0.36, _fur, tilt, 4)
		builder.add_cone(Vector3(0.18 * side, 1.2, 0.39), 0.07, 0.24, _light, tilt, 4)
		builder.add_box(Vector3(0.14 * side, 0.97, 0.62), Vector3(0.08, 0.1, 0.05), DARK)
		builder.add_box(Vector3(0.12 * side, 1.0, 0.65), Vector3(0.03, 0.03, 0.02), GLINT)


func _add_tail(builder: RefCounted) -> void:
	var middle := TAIL_ROOT + TAIL_DIRECTION * 0.4 * _bushiness
	var radius := 0.2 * _bushiness
	var inner := TAIL_ROOT.lerp(middle, 0.5)
	var outer := middle + TAIL_DIRECTION * 0.17 * _bushiness
	builder.add_cone(
		inner, radius, 0.4 * _bushiness, _fur, Vector3(TAIL_ANGLE + 180.0, 0.0, 0.0), 7
	)
	builder.add_cone(outer, radius, 0.34 * _bushiness, _light, Vector3(TAIL_ANGLE, 0.0, 0.0), 7)
