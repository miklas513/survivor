extends RefCounted

const PLANKS := 6
const SPAN := 4.6
const WIDTH := 5.0
const STONE := Color(0.56, 0.48, 0.46)
const DARK_STONE := Color(0.44, 0.37, 0.37)


func build(builder: RefCounted) -> void:
	var depth := SPAN / PLANKS
	for plank in PLANKS:
		var z := (plank + 0.5) * depth - SPAN * 0.5
		var shift := 0.12 * (plank % 3 - 1)
		var color := STONE if plank % 2 == 0 else DARK_STONE
		builder.add_box(Vector3(shift, 0.09, z), Vector3(WIDTH, 0.18, depth - 0.07), color)
	builder.add_box(Vector3(0.0, 0.04, 0.0), Vector3(WIDTH - 0.3, 0.14, SPAN - 0.1), DARK_STONE)
