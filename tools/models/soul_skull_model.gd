extends RefCounted

const BONE := Color(0.82, 1.0, 0.86)
const JAW := Color(0.5, 0.86, 0.62)
const GAP := Color(0.05, 0.2, 0.14)
const FLAME := Color(0.25, 0.9, 0.5)
const PALE_FLAME := Color(0.55, 1.0, 0.7)


func build(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 0.04, -0.06), Vector3(0.24, 0.23, 0.26), BONE)
	builder.add_box(Vector3(0.0, -0.18, -0.14), Vector3(0.24, 0.12, 0.2), JAW)
	for side in [-1.0, 1.0]:
		builder.add_box(Vector3(0.1 * side, 0.09, -0.27), Vector3(0.12, 0.13, 0.12), GAP)
		builder.add_cone(Vector3(0.12 * side, 0.08, 0.34), 0.12, 0.5, FLAME, Vector3(78.0, 14.0 * side, 0.0), 5)
	builder.add_cone(Vector3(0.0, 0.14, 0.42), 0.17, 0.72, PALE_FLAME, Vector3(80.0, 0.0, 0.0), 5)
