extends RefCounted

const CORE := Color(0.72, 1.0, 0.35)
const LEAF := Color(0.2, 0.68, 0.25)
const DARK_LEAF := Color(0.1, 0.45, 0.2)
const LEAF_COUNT := 5
const LEAF_DISTANCE := 0.3


func build(builder: RefCounted) -> void:
	builder.add_blob(Vector3.ZERO, Vector3(0.3, 0.3, 0.3), CORE)
	for index in LEAF_COUNT:
		var angle := TAU * index / LEAF_COUNT
		var place := Vector3(sin(angle), cos(angle), 0.0) * LEAF_DISTANCE
		var color := LEAF if index % 2 == 0 else DARK_LEAF
		builder.add_cone(place, 0.15, 0.4, color, Vector3(0.0, 0.0, -rad_to_deg(angle) - 50.0), 4)
