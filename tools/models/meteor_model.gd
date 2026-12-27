extends RefCounted

const ROCK := Color(0.32, 0.2, 0.2)
const EMBER := Color(1.0, 0.45, 0.1)
const FLAME := Color(1.0, 0.8, 0.25)


func build(builder: RefCounted) -> void:
	builder.add_blob(Vector3.ZERO, Vector3(0.6, 0.55, 0.6), ROCK, 7)
	builder.add_blob(Vector3(0.1, 0.18, -0.1), Vector3(0.58, 0.5, 0.58), EMBER, 6)
	builder.add_cone(Vector3(0.25, 0.75, -0.25), 0.42, 1.2, FLAME, Vector3(-20.0, 0.0, -20.0), 5)
