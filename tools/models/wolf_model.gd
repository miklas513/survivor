extends RefCounted

const HIP_HEIGHT := 0.62
const LEG_SWING := 0.65
const FANG := Color(0.97, 0.95, 0.9)

var _fur: Color
var _shade: Color
var _glow: Color
var _size: float


func _init(fur: Color, shade: Color, glow: Color, size: float) -> void:
	_fur = fur
	_shade = shade
	_glow = glow
	_size = size


func build(builder: RefCounted) -> void:
	builder.scale_everything(_size)
	for side in [-1.0, 1.0]:
		_add_leg(builder, Vector3(0.17 * side, 0.0, 0.4), LEG_SWING * side)
		_add_leg(builder, Vector3(0.17 * side, 0.0, -0.42), -LEG_SWING * side)
	builder.bob_with_steps()
	_add_body(builder)
	_add_head(builder)
	_add_crest(builder)


func _add_leg(builder: RefCounted, place: Vector3, swing: float) -> void:
	builder.swing_from(HIP_HEIGHT, swing)
	builder.add_tapered_box(place + Vector3.UP * 0.38, Vector3(0.15, 0.5, 0.2), 1.25, _shade)
	builder.add_box(place + Vector3(0.0, 0.08, 0.04), Vector3(0.16, 0.14, 0.24), _fur)
	builder.stop_swinging()


func _add_body(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 0.74, 0.28), Vector3(0.31, 0.3, 0.38), _fur, 7)
	builder.add_blob(Vector3(0.0, 0.7, -0.26), Vector3(0.25, 0.25, 0.42), _shade, 7)
	builder.add_cone(Vector3(0.0, 0.84, -0.84), 0.13, 0.62, _fur, Vector3(-112.0, 0.0, 0.0), 5)


func _add_head(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 0.98, 0.66), Vector3(0.23, 0.21, 0.25), _fur, 7)
	builder.add_tapered_box(Vector3(0.0, 0.9, 0.93), Vector3(0.2, 0.17, 0.3), 0.8, _shade)
	for side in [-1.0, 1.0]:
		builder.add_cone(Vector3(0.14 * side, 1.23, 0.58), 0.08, 0.26, _shade, Vector3(0.0, 0.0, -10.0 * side), 4)
		builder.add_box(Vector3(0.12 * side, 1.02, 0.84), Vector3(0.09, 0.06, 0.08), builder.glowing(_glow))
		builder.add_cone(Vector3(0.07 * side, 0.79, 1.02), 0.025, 0.1, FANG, Vector3(180.0, 0.0, 0.0), 4)


func _add_crest(builder: RefCounted) -> void:
	for spike in 4:
		var place := Vector3(0.0, 1.12 - 0.05 * spike, 0.4 - 0.26 * spike)
		builder.add_cone(place, 0.08, 0.36 - 0.05 * spike, builder.glowing(_glow), Vector3(-30.0, 0.0, 0.0), 4)
