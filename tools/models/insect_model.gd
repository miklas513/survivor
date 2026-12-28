extends RefCounted

const FLIGHT_HEIGHT := 1.2
const FLAP_AMPLITUDE := 0.7
const LEG := Color(0.14, 0.12, 0.12)

var _shell: Color
var _shade: Color
var _wing: Color
var _eye: Color


func _init(shell: Color, shade: Color, wing: Color, eye: Color) -> void:
	_shell = shell
	_shade = shade
	_wing = wing
	_eye = eye


func build(builder: RefCounted) -> void:
	builder.bob_with_steps()
	builder.add_blob(Vector3(0.0, FLIGHT_HEIGHT, 0.0), Vector3(0.22, 0.22, 0.26), _shell, 7)
	builder.add_blob(Vector3(0.0, 1.06, -0.42), Vector3(0.19, 0.18, 0.4), _shade, 7)
	builder.add_blob(Vector3(0.0, 1.2, 0.32), Vector3(0.17, 0.17, 0.16), _shade, 7)
	builder.add_cone(Vector3(0.0, 1.06, 0.6), 0.04, 0.46, LEG, Vector3(118.0, 0.0, 0.0), 4)
	for side in [-1.0, 1.0]:
		builder.add_blob(Vector3(0.12 * side, 1.26, 0.4), Vector3(0.09, 0.1, 0.08), builder.glowing(_eye), 6)
		for pair in 3:
			var place := Vector3(0.2 * side, 0.88, 0.16 - 0.2 * pair)
			builder.add_box(place, Vector3(0.04, 0.5, 0.04), LEG, Vector3(0.0, 0.0, 26.0 * side))
	builder.flap_from(1.36, FLAP_AMPLITUDE)
	for side in [-1.0, 1.0]:
		builder.add_tapered_box(Vector3(0.5 * side, 1.38, -0.02), Vector3(0.8, 0.03, 0.3), 0.9, _wing, Vector3(0.0, 16.0 * side, 0.0))
		builder.add_tapered_box(Vector3(0.4 * side, 1.35, -0.28), Vector3(0.6, 0.03, 0.22), 0.9, _wing, Vector3(0.0, -16.0 * side, 0.0))
	builder.stop_flapping()
