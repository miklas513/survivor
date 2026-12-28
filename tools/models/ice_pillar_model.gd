extends RefCounted

const ICE := Color(0.62, 0.92, 1.0)
const PALE_ICE := Color(0.86, 0.98, 1.0)
const HEART := Color(1.0, 0.82, 0.35)
const SNOW := Color(0.93, 0.97, 1.0)


func build(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 0.1, 0.0), Vector3(1.0, 0.22, 1.0), SNOW, 8)
	builder.add_tapered_box(Vector3(0.0, 1.0, 0.0), Vector3(1.15, 2.0, 1.15), 0.72, ICE, Vector3(0.0, 20.0, 3.0))
	builder.add_tapered_box(Vector3(0.0, 0.95, 0.0), Vector3(1.05, 1.9, 1.05), 0.75, PALE_ICE, Vector3(0.0, 65.0, 0.0))
	builder.add_cone(Vector3(0.05, 2.35, 0.0), 0.5, 0.9, PALE_ICE, Vector3(0.0, 0.0, -8.0), 4)
	for side in 4:
		var angle := TAU * side / 4.0 + 0.7
		var place := Vector3(cos(angle), 0.0, sin(angle))
		builder.add_gem(place * 0.6 + Vector3.UP * 1.1, 0.2, 0.6, builder.glowing(HEART), 4)
		builder.add_cone(place * 0.75 + Vector3.UP * 0.35, 0.18, 0.8, ICE, Vector3(sin(angle) * 25.0, 0.0, -cos(angle) * 25.0), 4)
