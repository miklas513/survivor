extends RefCounted

const RADIUS := 5.0
const ICE := Color(0.2, 0.62, 0.86)
const SHINE := Color(0.62, 0.92, 1.0)
const DEEP := Color(0.13, 0.47, 0.72)
const RIM := Color(0.92, 0.97, 1.0)
const RIM_BLOBS := 30
const SCRATCHES := 9


func build(builder: RefCounted) -> void:
	builder.add_blob(Vector3.ZERO, Vector3(RADIUS, 0.05, RADIUS), ICE, 20)
	builder.add_blob(Vector3(0.7, 0.015, 0.5), Vector3(RADIUS * 0.6, 0.05, RADIUS * 0.5), DEEP, 11)
	for blob in RIM_BLOBS:
		var angle := TAU * blob / RIM_BLOBS
		var size := 0.24 + 0.1 * (blob * 5 % 4)
		var place := Vector3(cos(angle), 0.0, sin(angle)) * (RADIUS + 0.1)
		builder.add_blob(place, Vector3(size, 0.12, size), RIM, 6)
	for scratch in SCRATCHES:
		var angle := scratch * 2.4
		var place := Vector3(cos(angle), 0.0, sin(angle)) * (0.8 + 0.4 * scratch) + Vector3.UP * 0.06
		var size := Vector3(1.6 - 0.1 * scratch, 0.02, 0.09)
		builder.add_box(place, size, SHINE, Vector3(0.0, 35.0 + scratch * 23.0, 0.0))
