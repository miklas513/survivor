extends RefCounted

const EDGE := Color(0.75, 0.95, 1.0)
const STEEL := Color(0.4, 0.78, 1.0)
const GOLD := Color(1.0, 0.78, 0.28)
const GRIP := Color(0.3, 0.2, 0.5)


func build(builder: RefCounted) -> void:
	var forward := Vector3(90.0, 0.0, 0.0)
	builder.add_tapered_box(Vector3(0.0, 0.0, 0.1), Vector3(0.26, 0.72, 0.07), 0.8, STEEL, forward)
	builder.add_box(Vector3(0.0, 0.0, 0.1), Vector3(0.07, 0.72, 0.1), EDGE, forward)
	builder.add_cone(Vector3(0.0, 0.0, 0.58), 0.13, 0.26, EDGE, forward, 4)
	builder.add_box(Vector3(0.0, 0.0, -0.3), Vector3(0.46, 0.09, 0.13), GOLD, forward)
	builder.add_box(Vector3(0.0, 0.0, -0.5), Vector3(0.09, 0.34, 0.09), GRIP, forward)
	builder.add_blob(Vector3(0.0, 0.0, -0.69), Vector3(0.08, 0.08, 0.08), GOLD, 5)
