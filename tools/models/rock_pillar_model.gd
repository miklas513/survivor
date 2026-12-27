extends RefCounted

const ROCK := Color(0.36, 0.33, 0.44)
const DARK_ROCK := Color(0.26, 0.24, 0.34)
const LIGHT_ROCK := Color(0.46, 0.43, 0.54)
const TOP := Color(0.2, 0.18, 0.27)


func build(builder: RefCounted) -> void:
	builder.add_tapered_box(Vector3(0.0, 0.9, 0.0), Vector3(2.7, 1.9, 2.5), 0.72, ROCK, Vector3(0.0, 20.0, 0.0))
	builder.add_tapered_box(Vector3(0.2, 1.1, -0.1), Vector3(2.4, 2.3, 2.6), 0.6, DARK_ROCK, Vector3(4.0, 64.0, -3.0))
	builder.add_tapered_box(Vector3(-0.85, 0.55, 0.6), Vector3(1.3, 1.2, 1.2), 0.6, LIGHT_ROCK, Vector3(0.0, 35.0, 6.0))
	builder.add_tapered_box(Vector3(0.95, 0.45, 0.65), Vector3(1.1, 1.0, 1.1), 0.55, DARK_ROCK, Vector3(0.0, 12.0, -8.0))
	builder.add_blob(Vector3(0.05, 2.0, -0.05), Vector3(0.95, 0.35, 0.85), TOP, 7)
	builder.add_blob(Vector3(-1.45, 0.14, -0.6), Vector3(0.34, 0.24, 0.3), ROCK, 5)
	builder.add_blob(Vector3(0.4, 0.14, 1.6), Vector3(0.3, 0.2, 0.26), LIGHT_ROCK, 5)
