extends RefCounted

const SIZE := 3.1
const HOLES := 4
const STONE := Color(0.5, 0.38, 0.28)
const FRAME := Color(0.34, 0.25, 0.2)
const HOLE := Color(0.1, 0.07, 0.07)
const RUNE := Color(0.8, 0.16, 0.12)


func build(builder: RefCounted) -> void:
	builder.add_box(Vector3(0.0, 0.03, 0.0), Vector3(SIZE + 0.4, 0.08, SIZE + 0.4), FRAME)
	builder.add_box(Vector3(0.0, 0.06, 0.0), Vector3(SIZE, 0.08, SIZE), STONE)
	for column in HOLES:
		for row in HOLES:
			var place := Vector3(column - 1.5, 0.0, row - 1.5) * SIZE / HOLES + Vector3.UP * 0.1
			builder.add_blob(place, Vector3(0.2, 0.02, 0.2), HOLE, 6)
	for side in 4:
		var turn := Basis(Vector3.UP, TAU * side / 4.0)
		var place := turn * Vector3(0.0, 0.09, SIZE * 0.5 + 0.08)
		builder.add_box(place, Vector3(1.9, 0.05, 0.14), RUNE, Vector3(0.0, 90.0 * side, 0.0))
