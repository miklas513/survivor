extends RefCounted

const STONE := Color(0.52, 0.52, 0.62)
const DARK_STONE := Color(0.36, 0.35, 0.46)
const GOLD := Color(1.0, 0.78, 0.32)
const PILLARS := 4


func build(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 0.08, 0.0), Vector3(1.25, 0.12, 1.25), DARK_STONE, 10)
	builder.add_blob(Vector3(0.0, 0.2, 0.0), Vector3(0.95, 0.12, 0.95), STONE, 8)
	builder.add_tapered_box(Vector3(0.0, 0.7, 0.0), Vector3(0.56, 0.9, 0.56), 0.7, STONE)
	builder.add_box(Vector3(0.0, 1.2, 0.0), Vector3(0.7, 0.12, 0.7), GOLD)
	for pillar in PILLARS:
		var direction := Vector3.BACK.rotated(Vector3.UP, TAU * (pillar + 0.5) / PILLARS)
		builder.add_tapered_box(direction * 0.92 + Vector3.UP * 0.6, Vector3(0.24, 1.0, 0.24), 0.7, DARK_STONE)
		builder.add_gem(direction * 0.92 + Vector3.UP * 1.26, 0.1, 0.3, GOLD, 4)
