extends RefCounted

const FUR := Color(0.42, 0.24, 0.62)
const DARK_FUR := Color(0.27, 0.15, 0.42)
const MEMBRANE := Color(0.62, 0.3, 0.82)
const EYE := Color(1.0, 0.45, 0.15)
const FANG := Color(0.97, 0.94, 0.88)

const FLIGHT_HEIGHT := 1.15
const FLAP_AMPLITUDE := 0.55


func build(builder: RefCounted) -> void:
	builder.bob_with_steps()
	_add_body(builder)
	builder.flap_from(FLIGHT_HEIGHT, FLAP_AMPLITUDE)
	for side in [-1.0, 1.0]:
		_add_wing(builder, side)
	builder.stop_flapping()


func _add_body(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, FLIGHT_HEIGHT, 0.0), Vector3(0.27, 0.27, 0.3), FUR)
	builder.add_cone(Vector3(0.0, 1.05, -0.3), 0.13, 0.3, DARK_FUR, Vector3(-105.0, 0.0, 0.0), 5)
	for side in [-1.0, 1.0]:
		builder.add_cone(Vector3(0.15 * side, 1.45, 0.05), 0.1, 0.3, DARK_FUR, Vector3(0.0, 0.0, -14.0 * side), 4)
		builder.add_box(Vector3(0.11 * side, 1.2, 0.27), Vector3(0.13, 0.11, 0.08), builder.glowing(EYE))
		builder.add_cone(Vector3(0.06 * side, 1.02, 0.27), 0.03, 0.11, FANG, Vector3(180.0, 0.0, 0.0), 4)


func _add_wing(builder: RefCounted, side: float) -> void:
	builder.add_box(Vector3(0.62 * side, 1.18, 0.16), Vector3(0.86, 0.06, 0.07), DARK_FUR)
	for finger in 3:
		var length := 0.52 - 0.1 * finger
		var place := Vector3((0.36 + 0.27 * finger) * side, 1.17, 0.16 - length * 0.5)
		builder.add_tapered_box(place, Vector3(0.28, length, 0.035), 1.0, MEMBRANE, Vector3(-90.0, 0.0, 0.0))
		var tip := place - Vector3(0.0, 0.0, length * 0.5 + 0.08)
		builder.add_cone(tip, 0.13, 0.17, MEMBRANE, Vector3(-90.0, 0.0, 0.0), 4)
