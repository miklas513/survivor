extends RefCounted

const WOOD := Color(0.45, 0.27, 0.16)
const WRAP := Color(0.7, 0.2, 0.16)
const IRON := Color(0.52, 0.58, 0.68)
const EDGE := Color(0.95, 0.98, 1.0)


func build(builder: RefCounted) -> void:
	builder.add_box(Vector3(0.0, 0.0, 0.1), Vector3(0.09, 0.09, 1.1), WOOD)
	builder.add_box(Vector3(0.0, 0.0, 0.48), Vector3(0.12, 0.12, 0.26), WRAP)
	builder.add_box(Vector3(0.0, 0.0, -0.32), Vector3(0.18, 0.14, 0.24), IRON)
	for side in [-1.0, 1.0]:
		var turn := Vector3(0.0, 0.0, -90.0 * side)
		builder.add_tapered_box(Vector3(0.24 * side, 0.0, -0.32), Vector3(0.09, 0.32, 0.26), 2.0, IRON, turn)
		builder.add_tapered_box(Vector3(0.43 * side, 0.0, -0.32), Vector3(0.08, 0.1, 0.56), 1.15, EDGE, turn)
