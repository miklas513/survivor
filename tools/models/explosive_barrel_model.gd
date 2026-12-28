extends RefCounted

const WOOD := Color(0.72, 0.16, 0.12)
const DARK_WOOD := Color(0.5, 0.1, 0.1)
const IRON := Color(0.22, 0.2, 0.26)
const SIGN := Color(1.0, 0.8, 0.2)


func build(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 0.62, 0.0), Vector3(0.62, 0.7, 0.62), WOOD, 10)
	builder.add_blob(Vector3(0.0, 0.62, 0.0), Vector3(0.6, 0.72, 0.6), DARK_WOOD, 7)
	for height in [0.32, 0.92]:
		builder.add_blob(Vector3(0.0, height, 0.0), Vector3(0.66, 0.08, 0.66), IRON, 10)
	builder.add_blob(Vector3(0.0, 1.3, 0.0), Vector3(0.4, 0.05, 0.4), IRON, 8)
	builder.add_blob(Vector3(0.0, 1.38, 0.0), Vector3(0.3, 0.07, 0.3), builder.glowing(SIGN), 3)
	builder.add_box(Vector3(0.12, 1.55, 0.0), Vector3(0.07, 0.4, 0.07), SIGN, Vector3(0.0, 0.0, -25.0))
	for turn in 4:
		var angle := TAU * turn / 4.0 + 0.4
		var place := Vector3(cos(angle) * 0.6, 0.62, sin(angle) * 0.6)
		builder.add_gem(place, 0.16, 0.42, builder.glowing(SIGN), 4)
