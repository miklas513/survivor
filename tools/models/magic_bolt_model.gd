extends RefCounted

const CORE := Color(0.95, 0.85, 1.0)
const ARCANE := Color(0.72, 0.38, 1.0)
const TRAIL := Color(0.45, 0.2, 0.9)


func build(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 0.0, -0.12), Vector3(0.13, 0.13, 0.2), CORE, 6)
	builder.add_cone(Vector3(0.0, 0.0, -0.28), 0.17, 0.3, ARCANE, Vector3(-90.0, 0.0, 0.0), 5)
	builder.add_cone(Vector3(0.0, 0.0, 0.2), 0.19, 0.66, ARCANE, Vector3(90.0, 0.0, 0.0), 5)
	builder.add_cone(Vector3(0.0, 0.0, 0.5), 0.1, 0.6, TRAIL, Vector3(90.0, 0.0, 0.0), 4)
