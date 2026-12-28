extends RefCounted

const FROST := Color(0.9, 0.98, 1.0)
const ICE := Color(0.5, 0.86, 1.0)
const DEEP_ICE := Color(0.25, 0.55, 0.95)


func build(builder: RefCounted) -> void:
	var forward := Vector3(-90.0, 0.0, 0.0)
	builder.add_cone(Vector3(0.0, 0.0, -0.32), 0.15, 0.66, FROST, forward, 5)
	builder.add_cone(Vector3(0.0, 0.0, 0.18), 0.15, 0.34, ICE, Vector3(90.0, 0.0, 0.0), 5)
	for side in [-1.0, 1.0]:
		builder.add_cone(Vector3(0.13 * side, 0.0, 0.06), 0.08, 0.42, DEEP_ICE, Vector3(-90.0, -20.0 * side, 0.0), 4)
