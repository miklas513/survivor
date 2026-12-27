extends RefCounted

const TRUNK := Color(0.45, 0.3, 0.2)
const DARK_LEAF := Color(0.2, 0.42, 0.2)
const LEAF := Color(0.3, 0.54, 0.22)
const LIGHT_LEAF := Color(0.42, 0.64, 0.26)


func build(builder: RefCounted) -> void:
	builder.add_tapered_box(Vector3(0.0, 0.75, 0.0), Vector3(0.44, 1.5, 0.44), 0.65, TRUNK)
	builder.add_box(Vector3(0.35, 1.5, 0.0), Vector3(0.16, 0.8, 0.16), TRUNK, Vector3(0.0, 0.0, -48.0))
	builder.add_blob(Vector3(0.0, 2.25, 0.0), Vector3(1.1, 0.8, 1.05), LEAF, 7)
	builder.add_blob(Vector3(0.75, 1.95, 0.25), Vector3(0.68, 0.52, 0.66), DARK_LEAF, 6)
	builder.add_blob(Vector3(-0.72, 2.0, -0.2), Vector3(0.66, 0.5, 0.7), DARK_LEAF, 6)
	builder.add_blob(Vector3(-0.12, 2.85, 0.1), Vector3(0.68, 0.5, 0.66), LIGHT_LEAF, 6)
