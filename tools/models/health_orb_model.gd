extends RefCounted

const LOBE_RADII := Vector3(0.2, 0.2, 0.15)


func build(builder: RefCounted) -> void:
	var tip_turn := Vector3(0.0, 0.0, 45.0)
	builder.add_box(Vector3.ZERO, Vector3(0.34, 0.34, 0.2), Color.WHITE, tip_turn)
	builder.add_blob(Vector3(-0.13, 0.14, 0.0), LOBE_RADII, Color.WHITE, 7)
	builder.add_blob(Vector3(0.13, 0.14, 0.0), LOBE_RADII, Color.WHITE, 7)
