extends RefCounted

const STALK := Color(0.8, 0.76, 0.6)
const CAP := Color(0.62, 0.28, 0.72)
const DARK_CAP := Color(0.44, 0.18, 0.54)
const SPORE := Color(0.72, 1.0, 0.25)


func build(builder: RefCounted) -> void:
	builder.add_tapered_box(Vector3(0.0, 0.45, 0.0), Vector3(0.5, 0.9, 0.5), 0.8, STALK)
	builder.add_blob(Vector3(0.0, 1.05, 0.0), Vector3(0.95, 0.5, 0.95), CAP, 9)
	builder.add_blob(Vector3(0.0, 0.9, 0.0), Vector3(0.98, 0.16, 0.98), DARK_CAP, 9)
	for spot in 7:
		var angle := spot * 2.4
		var reach := 0.3 + 0.07 * spot
		var place := Vector3(cos(angle) * reach, 1.42 - 0.045 * spot, sin(angle) * reach)
		builder.add_blob(place, Vector3(0.17, 0.11, 0.17), builder.glowing(SPORE), 6)
	for small in 3:
		var place := Vector3(cos(small * 2.1), 0.0, sin(small * 2.1)) * 0.75
		builder.add_blob(place + Vector3.UP * 0.35, Vector3(0.24, 0.16, 0.24), CAP, 6)
		builder.add_box(place + Vector3.UP * 0.15, Vector3(0.12, 0.3, 0.12), STALK)
