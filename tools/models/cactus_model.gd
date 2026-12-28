extends RefCounted

const GREEN := Color(0.3, 0.52, 0.28)
const DARK_GREEN := Color(0.2, 0.38, 0.24)
const FLOWER := Color(1.0, 0.45, 0.5)


func build(builder: RefCounted) -> void:
	builder.add_tapered_box(Vector3(0.0, 1.1, 0.0), Vector3(0.56, 2.2, 0.56), 0.85, GREEN)
	builder.add_tapered_box(Vector3(0.0, 1.1, 0.0), Vector3(0.56, 2.16, 0.56), 0.85, DARK_GREEN, Vector3(0.0, 45.0, 0.0))
	builder.add_blob(Vector3(0.0, 2.2, 0.0), Vector3(0.32, 0.2, 0.32), GREEN, 7)
	for side in [-1.0, 1.0]:
		var height: float = 1.15 + 0.2 * side
		builder.add_box(Vector3(0.5 * side, height, 0.0), Vector3(0.62, 0.3, 0.3), DARK_GREEN)
		builder.add_tapered_box(Vector3(0.7 * side, height + 0.42, 0.0), Vector3(0.32, 0.86, 0.32), 0.85, GREEN)
		builder.add_blob(Vector3(0.7 * side, height + 0.86, 0.0), Vector3(0.12, 0.1, 0.12), FLOWER, 5)
	builder.add_blob(Vector3(0.1, 2.42, 0.06), Vector3(0.14, 0.1, 0.14), FLOWER, 5)
