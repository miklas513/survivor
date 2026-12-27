extends RefCounted

const STONE := Color(0.5, 0.52, 0.56)
const DARK_STONE := Color(0.38, 0.4, 0.46)
const MOSS := Color(0.36, 0.52, 0.24)


func build(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 0.28, 0.0), Vector3(0.62, 0.46, 0.5), STONE, 6)
	builder.add_blob(Vector3(0.52, 0.16, 0.26), Vector3(0.34, 0.27, 0.32), DARK_STONE, 5)
	builder.add_blob(Vector3(-0.08, 0.6, -0.05), Vector3(0.4, 0.16, 0.32), MOSS, 6)
	builder.add_blob(Vector3(-0.55, 0.1, 0.32), Vector3(0.2, 0.15, 0.2), STONE, 5)
