extends RefCounted

const CORE := Color(1.0, 0.93, 0.55)
const FLAME := Color(1.0, 0.62, 0.14)
const OUTER_FLAME := Color(0.95, 0.3, 0.08)


func build(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 0.0, -0.08), Vector3(0.21, 0.21, 0.24), CORE)
	builder.add_blob(Vector3(0.0, 0.0, 0.02), Vector3(0.28, 0.27, 0.25), FLAME)
	builder.add_cone(Vector3(0.0, 0.0, 0.42), 0.24, 0.7, OUTER_FLAME, Vector3(90.0, 0.0, 0.0))
	for angle in [30.0, 150.0, 270.0]:
		var offset := Vector3.RIGHT.rotated(Vector3.BACK, deg_to_rad(angle)) * 0.2
		builder.add_cone(offset + Vector3(0.0, 0.0, 0.28), 0.11, 0.45, FLAME, Vector3(90.0, 0.0, 0.0), 4)
