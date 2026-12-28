extends RefCounted

const SKIN := Color(1.0, 0.86, 0.68)
const HAIR := Color(1.0, 0.56, 0.32)
const LEAF := Color(0.36, 0.78, 0.36)
const LIGHT_LEAF := Color(0.6, 0.92, 0.42)
const LANTERN := Color(0.85, 1.0, 0.35)
const WING := Color(0.78, 0.97, 1.0)
const DARK := Color(0.12, 0.09, 0.12)

const FLIGHT_HEIGHT := 1.35
const FLAP_AMPLITUDE := 0.6


func build(builder: RefCounted) -> void:
	builder.bob_with_steps()
	_add_body(builder)
	_add_head(builder)
	builder.flap_from(FLIGHT_HEIGHT, FLAP_AMPLITUDE)
	for side in [-1.0, 1.0]:
		_add_wing(builder, side, 0.5, 0.12, 0.62)
		_add_wing(builder, side, 0.34, -0.12, 0.42)
	builder.stop_flapping()


func _add_body(builder: RefCounted) -> void:
	builder.add_cone(Vector3(0.0, FLIGHT_HEIGHT - 0.06, 0.02), 0.2, 0.42, LEAF, Vector3.ZERO, 7)
	builder.add_cone(Vector3(0.0, FLIGHT_HEIGHT + 0.0, 0.02), 0.15, 0.3, LIGHT_LEAF, Vector3.ZERO, 5)
	var lantern := Vector3(0.0, FLIGHT_HEIGHT - 0.26, -0.16)
	builder.add_blob(lantern, Vector3(0.18, 0.18, 0.24), builder.glowing(LANTERN))
	for side in [-1.0, 1.0]:
		var foot := Vector3(0.07 * side, FLIGHT_HEIGHT - 0.34, 0.06)
		builder.add_box(foot, Vector3(0.05, 0.18, 0.05), SKIN)
		var hand := Vector3(0.17 * side, FLIGHT_HEIGHT + 0.0, 0.1)
		builder.add_box(hand, Vector3(0.05, 0.2, 0.05), SKIN, Vector3(-25.0, 0.0, 25.0 * side))


func _add_head(builder: RefCounted) -> void:
	var head := Vector3(0.0, FLIGHT_HEIGHT + 0.29, 0.03)
	builder.add_blob(head, Vector3(0.18, 0.18, 0.17), SKIN)
	builder.add_blob(head + Vector3(0.0, 0.07, -0.04), Vector3(0.21, 0.17, 0.18), HAIR)
	builder.add_blob(head + Vector3(0.0, 0.26, -0.05), Vector3(0.09, 0.09, 0.09), HAIR)
	for side in [-1.0, 1.0]:
		builder.add_box(head + Vector3(0.07 * side, -0.02, 0.16), Vector3(0.045, 0.06, 0.03), DARK)
		var feeler := head + Vector3(0.1 * side, 0.3, 0.06)
		builder.add_box(feeler, Vector3(0.02, 0.2, 0.02), HAIR, Vector3(15.0, 0.0, -22.0 * side))
		var bulb := head + Vector3(0.14 * side, 0.4, 0.09)
		builder.add_gem(bulb, 0.05, 0.1, builder.glowing(LANTERN))


func _add_wing(
	builder: RefCounted, side: float, length: float, depth: float, reach: float
) -> void:
	var place := Vector3(reach * 0.62 * side, FLIGHT_HEIGHT + 0.08, depth - 0.08)
	builder.add_blob(place, Vector3(length * 0.62, 0.025, length * 0.36), WING, 7)
