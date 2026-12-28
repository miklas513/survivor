extends RefCounted

const LENGTH := 5.6
const BARK := Color(0.4, 0.28, 0.2)
const DARK_BARK := Color(0.29, 0.2, 0.16)
const CUT := Color(0.76, 0.6, 0.38)
const RINGS := Color(0.58, 0.42, 0.26)
const MOSS := Color(0.36, 0.54, 0.24)
const LYING := Vector3(0.0, 0.0, 90.0)


func build(builder: RefCounted) -> void:
	var center := Vector3(0.0, 0.46, 0.0)
	for turn in [0.0, 45.0]:
		var color := BARK if turn == 0.0 else DARK_BARK
		builder.add_box(center, Vector3(LENGTH, 0.72, 0.72), color, Vector3(turn, 0.0, 0.0))
	for side in [-1.0, 1.0]:
		var end := center + Vector3(side * LENGTH * 0.5, 0.0, 0.0)
		builder.add_box(end, Vector3(0.1, 0.6, 0.6), CUT, Vector3(22.0, 0.0, 0.0))
		builder.add_box(end + Vector3(side * 0.05, 0.0, 0.0), Vector3(0.06, 0.3, 0.3), RINGS)
	for patch in 4:
		var x := -1.9 + patch * 1.25
		builder.add_blob(Vector3(x, 0.84, 0.05), Vector3(0.5, 0.11, 0.3), MOSS, 6)
	builder.add_tapered_box(Vector3(1.1, 1.0, 0.15), Vector3(0.24, 1.0, 0.24), 0.4, BARK, Vector3(20.0, 0.0, -25.0))
	builder.add_tapered_box(Vector3(-0.9, 0.9, -0.3), Vector3(0.2, 0.8, 0.2), 0.4, BARK, Vector3(-45.0, 0.0, 15.0))
