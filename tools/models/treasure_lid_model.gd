extends RefCounted

const WOOD := Color(0.66, 0.38, 0.17)
const LIGHT_WOOD := Color(0.76, 0.46, 0.21)
const GOLD := Color(1.0, 0.76, 0.24)
const HINGE_OFFSET := Vector3(0.0, 0.0, 0.5)
const BAND_SIDES: Array[float] = [-0.55, 0.55]


func build(builder: RefCounted) -> void:
	builder.add_box(HINGE_OFFSET + Vector3.UP * 0.12, Vector3(1.6, 0.24, 1.0), WOOD)
	builder.add_tapered_box(
		HINGE_OFFSET + Vector3.UP * 0.36, Vector3(1.6, 0.26, 1.0), 0.72, LIGHT_WOOD
	)
	for side in BAND_SIDES:
		builder.add_box(
			HINGE_OFFSET + Vector3(side, 0.12, 0.0), Vector3(0.18, 0.28, 1.08), GOLD
		)
		builder.add_tapered_box(
			HINGE_OFFSET + Vector3(side * 0.9, 0.39, 0.0), Vector3(0.18, 0.28, 1.08), 0.74, GOLD
		)
