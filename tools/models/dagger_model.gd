extends RefCounted

const EDGE := Color(0.95, 0.98, 1.0)
const STEEL := Color(0.62, 0.7, 0.8)
const GUARD := Color(0.86, 0.22, 0.3)
const GRIP := Color(0.25, 0.17, 0.2)


func build(builder: RefCounted) -> void:
	var forward := Vector3(-90.0, 0.0, 0.0)
	builder.add_cone(Vector3(0.0, 0.0, -0.3), 0.12, 0.62, EDGE, forward, 4)
	builder.add_box(Vector3(0.0, 0.0, 0.02), Vector3(0.14, 0.06, 0.12), STEEL, forward)
	builder.add_box(Vector3(0.0, 0.0, 0.08), Vector3(0.36, 0.07, 0.12), GUARD, forward)
	builder.add_box(Vector3(0.0, 0.0, 0.24), Vector3(0.09, 0.28, 0.09), GRIP, forward)
