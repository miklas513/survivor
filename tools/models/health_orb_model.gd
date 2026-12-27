extends RefCounted

const RED := Color(0.95, 0.16, 0.24)
const SHINE := Color(1.0, 0.72, 0.74)
const LOBE_RADII := Vector3(0.17, 0.17, 0.13)


func build(builder: RefCounted) -> void:
	builder.add_box(Vector3.ZERO, Vector3(0.32, 0.32, 0.2), RED, Vector3(0.0, 0.0, 45.0))
	builder.add_blob(Vector3(-0.125, 0.125, 0.0), LOBE_RADII, RED, 8)
	builder.add_blob(Vector3(0.125, 0.125, 0.0), LOBE_RADII, RED, 8)
	builder.add_blob(Vector3(-0.13, 0.17, 0.1), Vector3(0.06, 0.05, 0.05), SHINE, 5)
