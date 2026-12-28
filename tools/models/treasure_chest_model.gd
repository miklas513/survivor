extends RefCounted

const WOOD := Color(0.56, 0.31, 0.14)
const DARK_WOOD := Color(0.36, 0.19, 0.1)
const GOLD := Color(1.0, 0.76, 0.24)
const TREASURE := Color(1.0, 0.86, 0.4)
const BAND_SIDES: Array[float] = [-0.55, 0.55]


func build(builder: RefCounted) -> void:
	builder.add_box(Vector3(0.0, 0.1, 0.0), Vector3(1.7, 0.2, 1.1), DARK_WOOD)
	builder.add_box(Vector3(0.0, 0.45, 0.0), Vector3(1.6, 0.6, 1.0), WOOD)
	builder.add_box(Vector3(0.0, 0.76, 0.0), Vector3(1.68, 0.1, 1.08), GOLD)
	builder.add_blob(Vector3(0.0, 0.8, 0.0), Vector3(0.62, 0.2, 0.36), builder.glowing(TREASURE), 7)
	for side in BAND_SIDES:
		builder.add_box(Vector3(side, 0.42, 0.0), Vector3(0.18, 0.74, 1.1), GOLD)
	builder.add_box(Vector3(0.0, 0.62, 0.54), Vector3(0.34, 0.36, 0.1), GOLD)
	builder.add_box(Vector3(0.0, 0.6, 0.6), Vector3(0.09, 0.16, 0.04), DARK_WOOD)
