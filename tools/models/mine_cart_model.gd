extends RefCounted

const IRON := Color(0.38, 0.4, 0.48)
const DARK_IRON := Color(0.22, 0.23, 0.3)
const WOOD := Color(0.48, 0.32, 0.2)
const DARK_WOOD := Color(0.36, 0.23, 0.15)
const ORE := Color(0.3, 0.88, 1.0)
const GOLD_ORE := Color(1.0, 0.78, 0.28)


func build(builder: RefCounted) -> void:
	for side in [-1.0, 1.0]:
		builder.add_box(Vector3(0.0, 0.05, 0.36 * side), Vector3(2.6, 0.07, 0.08), IRON)
		for end in [-1.0, 1.0]:
			builder.add_blob(Vector3(0.42 * end, 0.22, 0.4 * side), Vector3(0.17, 0.17, 0.06), DARK_IRON, 8)
	for sleeper in 4:
		builder.add_box(Vector3(-0.96 + 0.64 * sleeper, 0.02, 0.0), Vector3(0.18, 0.05, 1.1), DARK_WOOD)
	builder.add_tapered_box(Vector3(0.0, 0.62, 0.0), Vector3(1.15, 0.64, 0.72), 1.22, WOOD)
	builder.add_box(Vector3(0.0, 0.92, 0.0), Vector3(1.46, 0.09, 0.96), IRON)
	builder.add_box(Vector3(0.0, 0.32, 0.0), Vector3(1.24, 0.09, 0.8), IRON)
	builder.add_gem(Vector3(-0.3, 1.05, 0.1), 0.2, 0.5, ORE, 5)
	builder.add_gem(Vector3(0.28, 1.02, -0.12), 0.19, 0.42, GOLD_ORE, 5)
	builder.add_blob(Vector3(0.02, 0.98, 0.16), Vector3(0.28, 0.16, 0.2), DARK_IRON, 6)
