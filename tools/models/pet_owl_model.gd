extends RefCounted

const FEATHERS := Color(0.55, 0.37, 0.24)
const DARK_FEATHERS := Color(0.36, 0.23, 0.17)
const CREAM := Color(0.98, 0.89, 0.72)
const EYE := Color(1.0, 0.78, 0.2)
const DARK := Color(0.1, 0.07, 0.08)
const BEAK := Color(1.0, 0.62, 0.2)

const FLIGHT_HEIGHT := 1.5
const FLAP_AMPLITUDE := 0.5


func build(builder: RefCounted) -> void:
	builder.bob_with_steps()
	_add_body(builder)
	_add_face(builder)
	builder.flap_from(FLIGHT_HEIGHT, FLAP_AMPLITUDE)
	for side in [-1.0, 1.0]:
		_add_wing(builder, side)
	builder.stop_flapping()


func _add_body(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, FLIGHT_HEIGHT - 0.04, 0.0), Vector3(0.27, 0.3, 0.29), FEATHERS)
	builder.add_blob(Vector3(0.0, FLIGHT_HEIGHT - 0.08, 0.1), Vector3(0.21, 0.24, 0.23), CREAM)
	var tail := Vector3(0.0, FLIGHT_HEIGHT - 0.12, -0.38)
	builder.add_tapered_box(tail, Vector3(0.2, 0.34, 0.05), 1.7, CREAM, Vector3(-105.0, 0.0, 0.0))
	for side in [-1.0, 1.0]:
		var foot := Vector3(0.09 * side, FLIGHT_HEIGHT - 0.35, 0.05)
		builder.add_box(foot, Vector3(0.07, 0.08, 0.12), BEAK)


func _add_face(builder: RefCounted) -> void:
	var head := Vector3(0.0, FLIGHT_HEIGHT + 0.32, 0.1)
	builder.add_blob(head, Vector3(0.31, 0.25, 0.27), FEATHERS)
	builder.add_cone(head + Vector3(0.0, -0.06, 0.3), 0.06, 0.15, BEAK, Vector3(150.0, 0.0, 0.0), 4)
	for side in [-1.0, 1.0]:
		var eye := head + Vector3(0.13 * side, 0.01, 0.17)
		builder.add_blob(eye, Vector3(0.14, 0.14, 0.09), CREAM)
		builder.add_blob(eye + Vector3(0.0, 0.01, 0.06), Vector3(0.09, 0.09, 0.05), builder.glowing(EYE))
		builder.add_box(eye + Vector3(0.0, 0.01, 0.11), Vector3(0.06, 0.07, 0.03), DARK)
		var tuft := head + Vector3(0.2 * side, 0.26, -0.02)
		builder.add_cone(tuft, 0.09, 0.24, DARK_FEATHERS, Vector3(0.0, 0.0, -28.0 * side), 4)


func _add_wing(builder: RefCounted, side: float) -> void:
	var flat := Vector3(-90.0, 0.0, 0.0)
	var arm := Vector3(0.52 * side, FLIGHT_HEIGHT + 0.02, 0.05)
	builder.add_box(arm, Vector3(0.62, 0.07, 0.22), DARK_FEATHERS)
	for feather in 3:
		var length := 0.42 - 0.07 * feather
		var place := Vector3((0.33 + 0.2 * feather) * side, FLIGHT_HEIGHT, -0.05 - length * 0.5)
		builder.add_tapered_box(place, Vector3(0.19, length, 0.05), 0.7, FEATHERS, flat)
		var tip := place - Vector3(0.0, 0.0, length * 0.5)
		builder.add_box(tip, Vector3(0.13, 0.055, 0.1), CREAM)
